import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show TableOrViewStatements;
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/drive_backup.dart';
import '../database/app_database.dart';
import '../services/database_file_service.dart';
import '../services/google_auth_service.dart';
import '../services/google_drive_service.dart';
import 'user_preferences_repository.dart';

/// Backs this device's database up to the connected Google account's
/// hidden Drive `appDataFolder`, and stages a backup for restore on the
/// next start. One repository, so no use case (PRD → Cloud Backup).
///
/// Every command that needs Drive first runs the account check (D-19), and
/// every Drive call maps the failures the user can act on to a
/// [BackupException]. Logs nothing.
class BackupRepository(
  final AppDatabase _db,
  final UserPreferencesRepository _prefs,
  final GoogleAuthService _auth,
  final GoogleDriveService _drive,
  final DatabaseFileService _files, {
  required final Future<String> Function() _appVersion,
  final DateTime Function() _clock = DateTime.now,
}) {
  /// Whether an automatic backup is due. Reads preferences only, so a
  /// device that is not connected, or is `off`, never touches
  /// `google_sign_in`. The 4-hour slack keeps a user who opens Ledgerly at
  /// about the same time each day on a daily backup. A last backup in the
  /// future (the clock was ahead, then corrected) counts as due.
  Future<bool> isDue() async {
    if (await _prefs.getBackupAccountEmail() == null) return false;
    final period = switch (await _prefs.getBackupFrequency()) {
      BackupFrequency.off => null,
      BackupFrequency.daily => const Duration(hours: 20),
      BackupFrequency.weekly => const Duration(days: 6, hours: 20),
    };
    if (period == null) return false;
    final last = await _prefs.getLastBackupAt();
    final now = _clock();
    return last == null || now.isBefore(last) || now.difference(last) >= period;
  }

  /// The connected account and its backups, newest first. Null when this
  /// device is not connected, with no plugin call. The token check and the
  /// list run one after the other: the list must not run with another
  /// account's token.
  Future<BackupAccount?> account() async {
    final email = await _prefs.getBackupAccountEmail();
    if (email == null) return null;
    final token = await _token();
    final listed = await _mapDio(token, () => _drive.list(token));
    return (
      email: email,
      backups: _backups(listed, await _prefs.getDeviceId()),
    );
  }

  /// Uploads a snapshot of the database, then deletes this device's older
  /// backups. If any step fails, the previous backup stays in Drive.
  Future<void> backUp() async {
    final token = await _token();
    var deviceId = await _prefs.getDeviceId() ?? await _newDeviceId();
    // Before the snapshot, so an offline attempt fails without writing one.
    final previous = await _mapDio(token, () => _drive.list(token));
    final own = [
      for (final b in _backups(previous, deviceId))
        if (b.isThisDevice) b.createdAt,
    ];
    // A same-id file at pending_backup_at is this device's own upload whose
    // response was lost: it is in Drive, so it is the last backup.
    var last = await _prefs.getLastBackupAt();
    final pending = await _prefs.getPendingBackupAt();
    if (pending != null &&
        own.contains(pending) &&
        (last == null || pending.isAfter(last))) {
      await _prefs.setLastBackupAt(last = pending);
    }
    // A same-id file newer than this device's last backup was made by
    // another install that copied this database: take a new id, so the
    // prune below deletes none of its files. With no last backup, every
    // same-id file is another install's.
    if (own.any((at) => last == null || at.isAfter(last))) {
      deviceId = await _newDeviceId();
    }
    final snapshot = await _files.snapshotFile();
    try {
      // `exclusively` takes the connection without a transaction, which
      // VACUUM INTO needs.
      await _db.exclusively(
        () => _db.customStatement('VACUUM INTO ?', [snapshot.path]),
      );
      if (await _attached(snapshot.path, _check) != _db.schemaVersion) {
        throw const BackupException(BackupFailure.corrupt);
      }
      // One read: created_at, pending_backup_at and last_backup_at must be
      // equal, or the clone check would take this device's own file for
      // another install's.
      final now = _clock();
      final properties = {
        'schema_version': '${_db.schemaVersion}',
        'app_version': await _appVersion(),
        'created_at': now.toUtc().toIso8601String(),
        'platform': Platform.operatingSystem,
        'device_id': deviceId,
      };
      await _prefs.setPendingBackupAt(now);
      final uploaded = await _mapDio(
        token,
        () => _drive.upload(token, snapshot, properties),
      );
      if (uploaded.size != await snapshot.length()) {
        // By id, so only the file just created goes.
        await _mapDio(token, () => _drive.delete(token, uploaded.id));
        throw const BackupException(BackupFailure.corrupt);
      }
      // Written before the prune, so a process killed during it leaves no
      // own file newer than last_backup_at.
      await _prefs.setLastBackupAt(now);
      await _prefs.setPendingBackupAt(null);
      for (final file in previous) {
        if (file.appProperties['device_id'] == deviceId) {
          await _mapDio(token, () => _drive.delete(token, file.id));
        }
      }
    } finally {
      if (await snapshot.exists()) await snapshot.delete();
    }
  }

  /// Downloads [b], checks it, gives it this device's identity (D-15),
  /// migrates it if older, and stages it for the next start. Nothing in
  /// Drive or in the open database changes.
  Future<void> stageRestore(DriveBackup b) async {
    final token = await _token();
    // A backup from another device, or a device without an id, takes a
    // new id, so this device's next backup can never prune that device's
    // file. Only the staged file gets it, so a failed restore keeps the
    // device's id.
    final deviceId = await _prefs.getDeviceId() == b.deviceId
        ? b.deviceId
        : const Uuid().v4();
    final part = await _files.restoreDownloadFile();
    try {
      await _mapDio(token, () => _drive.download(token, b.id, part.path));
      final version = await _attached(part.path, () async {
        final version = await _check();
        // Drift's onUpgrade also runs on a downgrade, so a newer file must
        // never be opened.
        if (version > _db.schemaVersion) {
          throw const BackupException(BackupFailure.newerSchema);
        }
        // The connection, the id and the frequency belong to the device;
        // a device that never set a frequency keeps the backup's. The
        // restore time stands in for the last backup, so no automatic
        // backup runs for one period, and pending_backup_at goes. The
        // INSERT … SELECT copies raw JSON rows; the bound values are
        // encoded as setDeviceId and setLastBackupAt write them.
        await _db.customStatement('''
          DELETE FROM staged.user_preferences
            WHERE key IN ('device_id', 'backup_account_email', 'last_backup_at',
                          'pending_backup_at')
               OR (key = 'backup_frequency'
                   AND EXISTS (SELECT 1 FROM main.user_preferences
                               WHERE key = 'backup_frequency'))''');
        await _db.customStatement('''
          INSERT INTO staged.user_preferences
            SELECT key, value FROM main.user_preferences
            WHERE key IN ('backup_account_email', 'backup_frequency')''');
        await _db.customStatement(
          'INSERT INTO staged.user_preferences (key, value) '
          "VALUES ('device_id', ?), ('last_backup_at', ?)",
          [
            jsonEncode(deviceId),
            jsonEncode(_clock().toUtc().toIso8601String()),
          ],
        );
        return version;
      });
      // Opened now, while the old database is still open, so a failure
      // shows on the Backup screen rather than as a rollback at the next
      // start: opening migrates an older file, and the preferences
      // bootstrap reads before its first frame must decode.
      final staged = AppDatabase(NativeDatabase.createInBackground(part));
      try {
        if (version < _db.schemaVersion) {
          final checks = await staged.customSelect('PRAGMA quick_check').get();
          if (checks.any((row) => row.read<String>('quick_check') != 'ok')) {
            throw const BackupException(BackupFailure.corrupt);
          }
        }
        final prefs = DriftUserPreferencesRepository(staged);
        await Future.wait([
          prefs.getThemeMode(),
          prefs.getLocale(),
          prefs.getSplashEnabled(),
          prefs.getSplashStartDate(),
          prefs.getFirstRunComplete(),
          prefs.getDefaultCurrency(),
        ]);
      } on PreferenceDecodeException {
        // Most likely a value only a newer Ledgerly writes, such as a new
        // theme, at the same schema version.
        throw const BackupException(BackupFailure.newerSchema);
      } finally {
        await staged.close();
      }
      await _files.stageRestore();
    } finally {
      // Deletes the part and its -journal, if a failure left them.
      await _files.restoreDownloadFile();
    }
  }

  /// From a Connect or Reconnect tap: stores the picked account, then
  /// returns its newest backup to offer for restore (D-25), or null when
  /// the picker is cancelled or there is nothing to offer. The newest
  /// backup is offered when it is restorable and was created after this
  /// device's last backup or restore; a device with neither is offered it
  /// only while it has no transactions to lose.
  Future<DriveBackup?> connect() async {
    final email = await _auth.connect();
    if (email == null) return null;
    await _prefs.setBackupAccountEmail(email);
    final newest = (await account())!.backups.firstOrNull;
    if (newest == null || !newest.restorable) return null;
    final last = await _prefs.getLastBackupAt();
    final offer = last == null
        ? await _db.transactions.count().getSingle() == 0
        : newest.createdAt.isAfter(last);
    return offer ? newest : null;
  }

  /// This device only (D-16): no revoke and no network, so other devices
  /// keep backing up. The local writes come first, because `signOut()`
  /// can throw on Android; once the email is null nothing calls the
  /// plugin silently.
  Future<void> disconnect() async {
    await _prefs.setBackupAccountEmail(null);
    await _prefs.setBackupFrequency(BackupFrequency.off);
    await _auth.signOut();
  }

  /// Deletes [b] from Drive for good: `appDataFolder` files cannot be
  /// trashed. A file already gone counts as deleted.
  Future<void> delete(DriveBackup b) async {
    final token = await _token();
    await _mapDio(token, () => _drive.delete(token, b.id));
  }

  /// The account check (D-19): a token for the stored account, or
  /// [BackupFailure.notAuthorized]. The silent token names no account, so
  /// Drive's `about.get` says whose it is.
  Future<String> _token() async {
    final email = await _prefs.getBackupAccountEmail();
    if (email == null) throw const BackupException(BackupFailure.notAuthorized);
    final token = await _auth.accessToken();
    if (token == null) throw const BackupException(BackupFailure.notAuthorized);
    final owner = await _mapDio(token, () => _drive.accountEmail(token));
    if (owner.toLowerCase() != email.toLowerCase()) {
      throw const BackupException(BackupFailure.notAuthorized);
    }
    return token;
  }

  /// Maps the Drive failures the user can act on. Any other status
  /// rethrows, and the caller reports it as unknown. A 401 first drops
  /// [token] from the SDK's cache, so the next try gets a fresh one.
  Future<T> _mapDio<T>(String token, Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      switch (e) {
        case DioException(
          type: DioExceptionType.connectionTimeout ||
              DioExceptionType.sendTimeout ||
              DioExceptionType.receiveTimeout ||
              DioExceptionType.connectionError,
        ):
        // A connection lost mid-transfer reaches dio as a raw socket or
        // HTTP error, which it wraps with type unknown.
        case DioException(error: SocketException() || HttpException()):
          throw const BackupException(BackupFailure.noNetwork);
        case DioException(response: Response(statusCode: 401)):
          await _auth.clearToken(token);
          throw const BackupException(BackupFailure.notAuthorized);
        case DioException(
              response: Response(
                statusCode: 403,
                data: {'error': {'errors': final List<Object?> errors}},
              ),
            )
            when errors.any(
              (error) =>
                  error is Map && error['reason'] == 'storageQuotaExceeded',
            ):
          throw const BackupException(BackupFailure.storageFull);
      }
      rethrow;
    }
  }

  Future<String> _newDeviceId() async {
    final id = const Uuid().v4();
    await _prefs.setDeviceId(id);
    return id;
  }

  /// Runs [body] with the database file at [path] attached as `staged`,
  /// from the open connection, so no second Drift instance runs migrations
  /// on a file that might be newer. Any error other than a
  /// [BackupException] means the file is not a usable database: SQLite
  /// already rejects a non-database or truncated file at `ATTACH`.
  Future<T> _attached<T>(String path, Future<T> Function() body) async {
    try {
      return await _db.exclusively(() async {
        await _db.customStatement('ATTACH DATABASE ? AS staged', [path]);
        try {
          return await body();
        } finally {
          await _db.customStatement('DETACH DATABASE staged');
        }
      });
    } on BackupException {
      rethrow;
    } on Exception {
      throw const BackupException(BackupFailure.corrupt);
    }
  }

  /// The attached file's `user_version`, after `quick_check`. A version
  /// below 1 is rejected: Drift would treat the file as new and run
  /// `onCreate` over its tables.
  Future<int> _check() async {
    final checks = await _db.customSelect('PRAGMA staged.quick_check').get();
    final version = await _db
        .customSelect('PRAGMA staged.user_version')
        .getSingle();
    final userVersion = version.read<int>('user_version');
    if (checks.any((row) => row.read<String>('quick_check') != 'ok') ||
        userVersion < 1) {
      throw const BackupException(BackupFailure.corrupt);
    }
    return userVersion;
  }

  /// The listed files whose five appProperties keys parse, newest first.
  List<DriveBackup> _backups(List<DriveFile> listed, String? deviceId) => [
    for (final file in listed)
      if (file.appProperties case {
        'schema_version': final schema,
        'app_version': final appVersion,
        'created_at': final created,
        'platform': final platform,
        'device_id': final id,
      })
        if ((int.tryParse(schema), DateTime.tryParse(created)) case (
          final version?,
          final createdAt?,
        ))
          (
            id: file.id,
            deviceId: id,
            createdAt: createdAt,
            platform: platform,
            appVersion: appVersion,
            sizeBytes: file.size,
            isThisDevice: id == deviceId,
            restorable: version <= _db.schemaVersion,
          ),
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}
