import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerly/data/database/app_database.dart';
import 'package:ledgerly/data/repositories/backup_repository.dart';
import 'package:ledgerly/data/repositories/user_preferences_repository.dart';
import 'package:ledgerly/data/services/database_file_service.dart';
import 'package:ledgerly/data/services/google_auth_service.dart';
import 'package:ledgerly/data/services/google_drive_service.dart';
import 'package:ledgerly/domain/models/drive_backup.dart';
import 'package:material_ui/material_ui.dart' show Locale, ThemeMode;
import 'package:mocktail/mocktail.dart';

import '_harness/generated/schema_v7.dart' as v7;
import '_harness/test_app_database.dart';

class MockGoogleAuthService extends Mock implements GoogleAuthService {}

class MockGoogleDriveService extends Mock implements GoogleDriveService {}

const _email = 'me@example.com';
const _token = 'token';
final _t0 = DateTime.utc(2026, 11, 23, 14);

Matcher _failsWith(BackupFailure failure) => throwsA(
  isA<BackupException>().having((e) => e.failure, 'failure', failure),
);

DioException _offline([
  DioExceptionType type = DioExceptionType.connectionError,
]) => DioException(requestOptions: RequestOptions(), type: type);

/// A connection lost after the request started: dio wraps the raw socket
/// or HTTP error with type `unknown`.
DioException _cutOff(Object error) =>
    DioException(requestOptions: RequestOptions(), error: error);

DioException _http(int status, [Object? body]) => DioException.badResponse(
  statusCode: status,
  requestOptions: RequestOptions(),
  response: Response(
    requestOptions: RequestOptions(),
    statusCode: status,
    data: body,
  ),
);

Map<String, Object?> _driveError(String reason) => {
  'error': {
    'code': 403,
    'errors': [
      {'domain': 'usageLimits', 'reason': reason},
    ],
  },
};

/// A backup on the list, as the screen passes it to a restore.
DriveBackup _backup(String id, {required String deviceId}) => (
  id: id,
  deviceId: deviceId,
  createdAt: _t0,
  platform: 'android',
  appVersion: '0.10.3',
  sizeBytes: 1,
  isThisDevice: false,
  restorable: true,
);

/// Every row of every table, except the backup preference rows, which a
/// restore takes from the device rather than the backup, or drops.
Future<Map<String, List<Map<String, Object?>>>> _dump(AppDatabase db) async {
  final dump = {
    for (final table in db.allTables)
      table.actualTableName: [
        for (final row
            in await db
                .customSelect('SELECT * FROM "${table.actualTableName}"')
                .get())
          row.data,
      ],
  };
  dump['user_preferences']!.removeWhere(
    (row) => const {
      'backup_frequency',
      'last_backup_at',
      'device_id',
      'backup_account_email',
      'pending_backup_at',
    }.contains(row['key']),
  );
  return dump;
}

Future<void> _insertTransaction(AppDatabase db, int id, RepositoryFixtures f) =>
    db.customStatement(
      'INSERT INTO transactions (id, uuid, amount_minor_units, currency, '
      'category_id, account_id, date, created_at, updated_at) '
      "VALUES (?, ?, ?, 'USD', ?, ?, 0, 0, 0)",
      <Object?>[id, 'uuid-$id', id * 100, f.expenseCategoryId, f.accountId],
    );

/// A listed Drive file with the five appProperties keys.
DriveFile _file(
  String id, {
  required String deviceId,
  DateTime? createdAt,
  String schemaVersion = '8',
}) => (
  id: id,
  size: 1,
  appProperties: {
    'schema_version': schemaVersion,
    'app_version': '0.10.3',
    'created_at': (createdAt ?? _t0).toIso8601String(),
    'platform': 'android',
    'device_id': deviceId,
  },
);

void main() {
  late Directory tmp;
  late Directory documents;
  late Directory cache;
  late Directory remote;
  late AppDatabase db;
  late DriftUserPreferencesRepository prefs;
  late MockGoogleAuthService auth;
  late MockGoogleDriveService drive;
  late DatabaseFileService files;
  late DateTime now;
  late List<DriveFile> driveFiles;
  late BackupRepository repo;

  setUpAll(() {
    registerFallbackValue(File(''));
    registerFallbackValue(<String, String>{});
    // Reading a staged file and migrating an older backup open a second
    // AppDatabase on purpose.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('backup_repository');
    documents = Directory('${tmp.path}/documents')..createSync();
    cache = Directory('${tmp.path}/cache')..createSync();
    remote = Directory('${tmp.path}/drive')..createSync();
    db = newFileTestAppDatabase(File('${documents.path}/ledgerly.sqlite'));
    prefs = DriftUserPreferencesRepository(db);
    auth = MockGoogleAuthService();
    drive = MockGoogleDriveService();
    files = DatabaseFileService(
      documentsDirectory: () async => documents,
      temporaryDirectory: () async => cache,
    );
    now = _t0;
    driveFiles = [];
    repo = BackupRepository(
      db,
      prefs,
      auth,
      drive,
      files,
      appVersion: () async => '0.10.4',
      clock: () => now,
    );
    await prefs.setBackupAccountEmail(_email);
    when(() => auth.accessToken()).thenAnswer((_) async => _token);
    when(() => drive.accountEmail(_token)).thenAnswer((_) async => _email);
    when(() => drive.list(_token)).thenAnswer((_) async => driveFiles);
    // Drive keeps the upload as `<remote>/new`.
    when(() => drive.upload(_token, any(), any()))
        .thenAnswer((invocation) async {
          final snapshot = invocation.positionalArguments[1] as File;
          final copy = snapshot.copySync('${remote.path}/new');
          return (id: 'new', size: copy.lengthSync());
        });
    when(() => drive.delete(_token, any())).thenAnswer((_) async {});
    when(() => drive.download(_token, any(), any()))
        .thenAnswer((invocation) async {
          final id = invocation.positionalArguments[1] as String;
          File('${remote.path}/$id')
              .copySync(invocation.positionalArguments[2] as String);
        });
  });

  File documentsFile(String name) => File('${documents.path}/$name');

  /// Runs [body] with the file at [path] attached to the live database as
  /// `f`, so a test can read it without Drift migrating it.
  Future<T> attached<T>(String path, Future<T> Function() body) async {
    await db.customStatement('ATTACH DATABASE ? AS f', [path]);
    try {
      return await body();
    } finally {
      await db.customStatement('DETACH DATABASE f');
    }
  }

  /// Puts a copy of the live database in Drive as [id].
  Future<void> putBackup(String id, {int? userVersion}) async {
    final path = '${remote.path}/$id';
    await db.customStatement('VACUUM INTO ?', [path]);
    if (userVersion != null) {
      await attached(
        path,
        () => db.customStatement('PRAGMA f.user_version = $userVersion'),
      );
    }
  }

  /// Reads the staged `ledgerly.sqlite.restore` through the preferences API.
  Future<T> readStaged<T>(
    Future<T> Function(UserPreferencesRepository prefs) read,
  ) async {
    final staged = newFileTestAppDatabase(
      documentsFile('ledgerly.sqlite.restore'),
    );
    try {
      return await read(DriftUserPreferencesRepository(staged));
    } finally {
      await staged.close();
    }
  }

  void expectNothingStaged() {
    expect(documentsFile('ledgerly.sqlite.restore').existsSync(), isFalse);
    expect(documentsFile('ledgerly.sqlite.restore.part').existsSync(), isFalse);
  }

  File snapshot() => File('${cache.path}/ledgerly-backup.sqlite');

  /// Drive stores each upload as `<remote>/up-N` and lists it, but the
  /// responses to the first [lost] uploads never arrive.
  void loseResponses(int lost) {
    var uploads = 0;
    when(() => drive.upload(_token, any(), any()))
        .thenAnswer((invocation) async {
          final id = 'up-${uploads++}';
          final snapshot = invocation.positionalArguments[1] as File;
          final size = snapshot.copySync('${remote.path}/$id').lengthSync();
          driveFiles = [
            ...driveFiles,
            (
              id: id,
              size: size,
              appProperties:
                  invocation.positionalArguments[2] as Map<String, String>,
            ),
          ];
          if (uploads <= lost) throw _offline(DioExceptionType.receiveTimeout);
          return (id: id, size: size);
        });
  }

  Map<String, String> uploadedProperties() =>
      verify(() => drive.upload(_token, any(), captureAny())).captured.single
          as Map<String, String>;

  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  group('isDue', () {
    Future<bool> dueAfter(BackupFrequency frequency, Duration? since) async {
      await prefs.setBackupFrequency(frequency);
      if (since != null) await prefs.setLastBackupAt(_t0.subtract(since));
      return repo.isDue();
    }

    test('is false when not connected, with no call on auth', () async {
      await prefs.setBackupAccountEmail(null);

      expect(await dueAfter(BackupFrequency.daily, null), isFalse);
      verifyZeroInteractions(auth);
    });

    test('is false when off, with no call on auth', () async {
      expect(await dueAfter(BackupFrequency.off, null), isFalse);
      verifyZeroInteractions(auth);
    });

    test('daily: due when never backed up, then after 20 hours', () async {
      expect(await dueAfter(BackupFrequency.daily, null), isTrue);
      expect(
        await dueAfter(BackupFrequency.daily, const Duration(hours: 19)),
        isFalse,
      );
      expect(
        await dueAfter(BackupFrequency.daily, const Duration(hours: 20)),
        isTrue,
      );
    });

    test('daily: due when the last backup is in the future', () async {
      expect(
        await dueAfter(BackupFrequency.daily, const Duration(days: -30)),
        isTrue,
      );
    });

    test('weekly: due after 6 days 20 hours', () async {
      expect(
        await dueAfter(
          BackupFrequency.weekly,
          const Duration(days: 6, hours: 19),
        ),
        isFalse,
      );
      expect(
        await dueAfter(
          BackupFrequency.weekly,
          const Duration(days: 6, hours: 20),
        ),
        isTrue,
      );
    });
  });

  group('account', () {
    test('is null when not connected, with no call on auth', () async {
      await prefs.setBackupAccountEmail(null);

      expect(await repo.account(), isNull);
      verifyZeroInteractions(auth);
    });

    test('a null token is notAuthorized, with no Drive call', () async {
      when(() => auth.accessToken()).thenAnswer((_) async => null);

      await expectLater(
        repo.account(),
        _failsWith(BackupFailure.notAuthorized),
      );
      verifyZeroInteractions(drive);
    });

    test('another account\'s token is notAuthorized, with no list', () async {
      when(() => drive.accountEmail(_token))
          .thenAnswer((_) async => 'other@example.com');

      await expectLater(
        repo.account(),
        _failsWith(BackupFailure.notAuthorized),
      );
      verifyNever(() => drive.list(any()));
    });

    test(
      'returns the stored email, which passes in other letter case',
      () async {
        await prefs.setBackupAccountEmail('Me@Example.com');

        expect((await repo.account())!.email, 'Me@Example.com');
      },
    );

    test('lists parsed backups newest first, skipping bad files', () async {
      await prefs.setDeviceId('mine');
      driveFiles = [
        _file('old', deviceId: 'mine', createdAt: _t0),
        _file(
          'newer',
          deviceId: 'theirs',
          createdAt: _t0.add(const Duration(days: 1)),
          schemaVersion: '${db.schemaVersion + 1}',
        ),
        _file('no-key', deviceId: 'x')..appProperties.remove('platform'),
        _file('bad-version', deviceId: 'x', schemaVersion: 'v8'),
        (
          id: 'bad-date',
          size: 1,
          appProperties: {
            ..._file('', deviceId: 'x').appProperties,
            'created_at': 'yesterday',
          },
        ),
      ];

      expect((await repo.account())!.backups, [
        (
          id: 'newer',
          deviceId: 'theirs',
          createdAt: _t0.add(const Duration(days: 1)),
          platform: 'android',
          appVersion: '0.10.3',
          sizeBytes: 1,
          isThisDevice: false,
          restorable: false,
        ),
        (
          id: 'old',
          deviceId: 'mine',
          createdAt: _t0,
          platform: 'android',
          appVersion: '0.10.3',
          sizeBytes: 1,
          isThisDevice: true,
          restorable: true,
        ),
      ]);
    });
  });

  group('backUp', () {
    test('uploads a snapshot tagged with exactly the five appProperties, '
        'then deletes the snapshot', () async {
      await repo.backUp();

      final deviceId = await prefs.getDeviceId();
      expect(deviceId, matches(uuidV4));
      expect(uploadedProperties(), {
        'schema_version': '${db.schemaVersion}',
        'app_version': '0.10.4',
        'created_at': '2026-11-23T14:00:00.000Z',
        'platform': Platform.operatingSystem,
        'device_id': deviceId,
      });
      expect(await prefs.getLastBackupAt(), _t0);
      expect(snapshot().existsSync(), isFalse);
    });

    test('lists, uploads, writes last_backup_at, then prunes only this '
        'device\'s files, including the one from its last backup', () async {
      final previous = _t0.subtract(const Duration(days: 1));
      await prefs.setDeviceId('mine');
      await prefs.setLastBackupAt(previous);
      driveFiles = [
        _file('my-old', deviceId: 'mine', createdAt: previous),
        _file('theirs', deviceId: 'theirs'),
        (id: 'untagged', size: 1, appProperties: {}),
      ];
      DateTime? lastBackupAtWhenPruned;
      when(() => drive.delete(_token, 'my-old')).thenAnswer((_) async {
        lastBackupAtWhenPruned = await prefs.getLastBackupAt();
      });

      await repo.backUp();

      verifyInOrder([
        () => drive.accountEmail(_token),
        () => drive.list(_token),
        () => drive.upload(_token, any(), any()),
        () => drive.delete(_token, 'my-old'),
      ]);
      expect(lastBackupAtWhenPruned, _t0);
      verifyNever(() => drive.delete(_token, 'theirs'));
      verifyNever(() => drive.delete(_token, 'untagged'));
    });

    test('a leftover snapshot does not stop the backup', () async {
      snapshot().writeAsStringSync('left by a killed process');

      await repo.backUp();

      verify(() => drive.upload(_token, any(), any())).called(1);
      expect(snapshot().existsSync(), isFalse);
    });

    test(
      'no token is notAuthorized, with no Drive call and no snapshot',
      () async {
        bool? snapshotWhenAsked;
        when(() => auth.accessToken()).thenAnswer((_) async {
          snapshotWhenAsked = snapshot().existsSync();
          return null;
        });

        await expectLater(
          repo.backUp(),
          _failsWith(BackupFailure.notAuthorized),
        );
        verifyZeroInteractions(drive);
        expect(snapshotWhenAsked, isFalse);
      },
    );

    test('another account\'s token is notAuthorized, with no list, upload '
        'or delete and no snapshot', () async {
      bool? snapshotWhenChecked;
      when(() => drive.accountEmail(_token)).thenAnswer((_) async {
        snapshotWhenChecked = snapshot().existsSync();
        return 'other@example.com';
      });

      await expectLater(repo.backUp(), _failsWith(BackupFailure.notAuthorized));
      verify(() => drive.accountEmail(_token)).called(1);
      verifyNoMoreInteractions(drive);
      expect(snapshotWhenChecked, isFalse);
    });

    test('the stored email in other letter case passes', () async {
      await prefs.setBackupAccountEmail('ME@example.COM');

      await repo.backUp();

      verify(() => drive.upload(_token, any(), any())).called(1);
    });
  });

  group('clone check', () {
    test('a same-id file newer than last_backup_at gives this device a new '
        'id and prunes nothing', () async {
      await prefs.setDeviceId('copied');
      await prefs.setLastBackupAt(_t0.subtract(const Duration(days: 2)));
      driveFiles = [
        _file(
          'clone',
          deviceId: 'copied',
          createdAt: _t0.subtract(const Duration(days: 1)),
        ),
      ];

      await repo.backUp();

      final deviceId = await prefs.getDeviceId();
      expect(deviceId, allOf(matches(uuidV4), isNot('copied')));
      expect(uploadedProperties()['device_id'], deviceId);
      verifyNever(() => drive.delete(any(), any()));
      final listed = (await repo.account())!.backups.single;
      expect((listed.id, listed.isThisDevice), ('clone', false));
    });

    test('a stored id with no last_backup_at and a same-id file gives a new '
        'id and prunes nothing', () async {
      await prefs.setDeviceId('copied');
      driveFiles = [_file('clone', deviceId: 'copied')];

      await repo.backUp();

      final deviceId = await prefs.getDeviceId();
      expect(deviceId, allOf(matches(uuidV4), isNot('copied')));
      expect(uploadedProperties()['device_id'], deviceId);
      verifyNever(() => drive.delete(any(), any()));
    });

    test('a same-id file at another time than pending_backup_at still gives '
        'a new id and prunes nothing', () async {
      await prefs.setDeviceId('copied');
      await prefs.setLastBackupAt(_t0.subtract(const Duration(days: 2)));
      // An upload that never reached Drive, after the clone's backup.
      await prefs.setPendingBackupAt(_t0.subtract(const Duration(hours: 12)));
      driveFiles = [
        _file(
          'clone',
          deviceId: 'copied',
          createdAt: _t0.subtract(const Duration(days: 1)),
        ),
      ];

      await repo.backUp();

      final deviceId = await prefs.getDeviceId();
      expect(deviceId, allOf(matches(uuidV4), isNot('copied')));
      expect(uploadedProperties()['device_id'], deviceId);
      verifyNever(() => drive.delete(any(), any()));
    });

    group('an upload whose response was lost', () {
      final previous = _t0.subtract(const Duration(days: 1));

      setUp(() async {
        await prefs.setDeviceId('mine');
        await prefs.setLastBackupAt(previous);
        driveFiles = [_file('my-old', deviceId: 'mine', createdAt: previous)];
      });

      test('is this device\'s own: the next backup keeps the id and prunes '
          'it, then clears pending_backup_at', () async {
        loseResponses(1);
        await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
        expect(await prefs.getPendingBackupAt(), _t0);
        now = _t0.add(const Duration(hours: 1));

        await repo.backUp();

        expect(await prefs.getDeviceId(), 'mine');
        expect(driveFiles.last.appProperties['device_id'], 'mine');
        verify(() => drive.delete(_token, 'my-old')).called(1);
        verify(() => drive.delete(_token, 'up-0')).called(1);
        expect(await prefs.getLastBackupAt(), now);
        expect(await prefs.getPendingBackupAt(), isNull);
      });

      test('is recorded as the last backup, so a second lost response '
          'leaves both as this device\'s own', () async {
        loseResponses(2);
        await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
        now = _t0.add(const Duration(hours: 1));
        await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
        expect(await prefs.getLastBackupAt(), _t0);
        now = _t0.add(const Duration(hours: 2));

        await repo.backUp();

        expect(await prefs.getDeviceId(), 'mine');
        expect(driveFiles.last.appProperties['device_id'], 'mine');
        for (final id in ['my-old', 'up-0', 'up-1']) {
          verify(() => drive.delete(_token, id)).called(1);
        }
      });

      test('before last_backup_at (the clock went back) leaves '
          'last_backup_at', () async {
        await prefs.setLastBackupAt(_t0);
        final pending = _t0.subtract(const Duration(hours: 1));
        await prefs.setPendingBackupAt(pending);
        driveFiles = [
          _file('my-last', deviceId: 'mine'),
          _file('orphan', deviceId: 'mine', createdAt: pending),
        ];
        when(() => drive.upload(_token, any(), any())).thenThrow(_offline());

        await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));

        expect(await prefs.getLastBackupAt(), _t0);
        expect(await prefs.getDeviceId(), 'mine');
      });
    });

    test('a first backup whose response was lost is this device\'s own: the '
        'next backup keeps the id and prunes it', () async {
      loseResponses(1);
      await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
      final deviceId = await prefs.getDeviceId();
      expect(await prefs.getLastBackupAt(), isNull);
      now = _t0.add(const Duration(hours: 1));

      await repo.backUp();

      expect(await prefs.getDeviceId(), deviceId);
      expect(driveFiles.last.appProperties['device_id'], deviceId);
      verify(() => drive.delete(_token, 'up-0')).called(1);
      expect(await prefs.getLastBackupAt(), now);
    });
  });

  group('errors', () {
    final previous = _t0.subtract(const Duration(days: 1));

    setUp(() async {
      await prefs.setDeviceId('mine');
      await prefs.setLastBackupAt(previous);
      driveFiles = [_file('my-old', deviceId: 'mine', createdAt: previous)];
    });

    test(
      'an offline list is noNetwork, with no snapshot and no upload',
      () async {
        bool? snapshotWhenListed;
        when(() => drive.list(_token)).thenAnswer((_) async {
          snapshotWhenListed = snapshot().existsSync();
          throw _offline();
        });

        await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
        expect(snapshotWhenListed, isFalse);
        verifyNever(() => drive.upload(any(), any(), any()));
      },
    );

    test('an offline account check is noNetwork', () async {
      when(() => drive.accountEmail(_token)).thenThrow(_offline());

      await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
    });

    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    ]) {
      test('an upload that fails with $type is noNetwork, deleting nothing '
          'and keeping last_backup_at', () async {
        when(() => drive.upload(_token, any(), any()))
            .thenThrow(_offline(type));

        await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
        verifyNever(() => drive.delete(any(), any()));
        expect(await prefs.getLastBackupAt(), previous);
        expect(snapshot().existsSync(), isFalse);
      });
    }

    for (final error in [
      const SocketException('Software caused connection abort'),
      const HttpException('Connection closed while receiving data'),
    ]) {
      test('an upload cut off mid-transfer by ${error.runtimeType} is '
          'noNetwork, deleting nothing and keeping last_backup_at', () async {
        when(() => drive.upload(_token, any(), any()))
            .thenThrow(_cutOff(error));

        await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
        verifyNever(() => drive.delete(any(), any()));
        expect(await prefs.getLastBackupAt(), previous);
        expect(snapshot().existsSync(), isFalse);
      });
    }

    test('403 storageQuotaExceeded is storageFull', () async {
      when(() => drive.upload(_token, any(), any()))
          .thenThrow(_http(403, _driveError('storageQuotaExceeded')));

      await expectLater(repo.backUp(), _failsWith(BackupFailure.storageFull));
    });

    test('401 clears the token, then is notAuthorized', () async {
      when(() => auth.clearToken(_token)).thenAnswer((_) async {});
      when(() => drive.list(_token)).thenThrow(_http(401));

      await expectLater(repo.backUp(), _failsWith(BackupFailure.notAuthorized));
      verify(() => auth.clearToken(_token)).called(1);
    });

    for (final (status, body) in [
      (403, _driveError('rateLimitExceeded')),
      (429, null),
      (500, null),
    ]) {
      test('$status rethrows', () async {
        final error = _http(status, body);
        when(() => drive.upload(_token, any(), any())).thenThrow(error);

        await expectLater(repo.backUp(), throwsA(same(error)));
        verifyNever(() => auth.clearToken(any()));
      });
    }

    test('an uploaded size that differs is corrupt, and deletes only the '
        'new file', () async {
      when(() => drive.upload(_token, any(), any()))
          .thenAnswer((_) async => (id: 'new', size: 1));

      await expectLater(repo.backUp(), _failsWith(BackupFailure.corrupt));
      verify(() => drive.delete(_token, 'new')).called(1);
      verifyNever(() => drive.delete(_token, 'my-old'));
      expect(await prefs.getLastBackupAt(), previous);
      expect(snapshot().existsSync(), isFalse);
    });

    test('a bad upload whose delete also fails is this device\'s own: the '
        'next backup keeps the id and prunes it', () async {
      // Drive lists the bad file, and the connection drops before its delete.
      when(() => drive.upload(_token, any(), any()))
          .thenAnswer((invocation) async {
            driveFiles = [
              ...driveFiles,
              (
                id: 'bad',
                size: 1,
                appProperties:
                    invocation.positionalArguments[2] as Map<String, String>,
              ),
            ];
            return (id: 'bad', size: 1);
          });
      when(() => drive.delete(_token, 'bad')).thenThrow(_offline());
      await expectLater(repo.backUp(), _failsWith(BackupFailure.noNetwork));
      loseResponses(0);
      when(() => drive.delete(_token, 'bad')).thenAnswer((_) async {});
      now = _t0.add(const Duration(hours: 1));

      await repo.backUp();

      expect(await prefs.getDeviceId(), 'mine');
      expect(driveFiles.last.appProperties['device_id'], 'mine');
      verify(() => drive.delete(_token, 'my-old')).called(1);
      verify(() => drive.delete(_token, 'bad')).called(2);
      expect(await prefs.getLastBackupAt(), now);
    });
  });

  group('stageRestore', () {
    test('round trip: restores every table, keeping this device\'s '
        'connection, frequency and id, with last_backup_at at the restore '
        'time, and changes nothing in Drive', () async {
      final fixtures = await seedRepositoryFixtures(db);
      await _insertTransaction(db, 1, fixtures);
      await _insertTransaction(db, 2, fixtures);
      await prefs.setThemeMode(ThemeMode.dark);
      await prefs.setLocale(const Locale('zh', 'TW'));
      await prefs.setSplashEnabled(false);
      await prefs.setDefaultCurrency('TWD');
      await prefs.setBackupFrequency(BackupFrequency.daily);
      await repo.backUp();
      final backedUp = await _dump(db);
      final deviceId = (await prefs.getDeviceId())!;
      // Edits after the backup, which the restore discards...
      await _insertTransaction(db, 3, fixtures);
      await db.customStatement('DELETE FROM transactions WHERE id = 1');
      await prefs.setThemeMode(ThemeMode.light);
      await prefs.setLocale(null);
      await prefs.setSplashEnabled(true);
      await prefs.setDefaultCurrency('JPY');
      // ...and this device's own settings, which it keeps.
      await prefs.setBackupFrequency(BackupFrequency.weekly);
      await prefs.setBackupAccountEmail('new@example.com');
      when(() => drive.accountEmail(_token))
          .thenAnswer((_) async => 'new@example.com');
      now = _t0.add(const Duration(days: 1));
      clearInteractions(drive);

      await repo.stageRestore(_backup('new', deviceId: deviceId));

      verifyNever(() => drive.upload(any(), any(), any()));
      verifyNever(() => drive.delete(any(), any()));
      await db.close();
      await files.applyStagedRestore();
      db = newFileTestAppDatabase(documentsFile('ledgerly.sqlite'));
      final restored = DriftUserPreferencesRepository(db);
      expect(await _dump(db), backedUp);
      expect(await restored.getThemeMode(), ThemeMode.dark);
      expect(await restored.getLocale(), const Locale('zh', 'TW'));
      expect(await restored.getSplashEnabled(), isFalse);
      expect(await restored.getDefaultCurrency(), 'TWD');
      expect(await restored.getBackupAccountEmail(), 'new@example.com');
      expect(await restored.getBackupFrequency(), BackupFrequency.weekly);
      expect(await restored.getDeviceId(), deviceId);
      expect(await restored.getLastBackupAt(), now);
      expect(
        documentsFile('ledgerly.sqlite.restore.part').existsSync(),
        isFalse,
      );
    });

    test('another device\'s backup gives this device a new id once it is '
        'swapped in, so its next backup prunes nothing', () async {
      final previous = _t0.subtract(const Duration(days: 1));
      await prefs.setDeviceId('theirs');
      await putBackup('theirs');
      await prefs.setDeviceId('mine');
      await prefs.setLastBackupAt(previous);

      await repo.stageRestore(_backup('theirs', deviceId: 'theirs'));

      expect(await prefs.getDeviceId(), 'mine');
      expect(
        await readStaged((staged) => staged.getDeviceId()),
        allOf(matches(uuidV4), isNot('mine')),
      );
      await db.close();
      await files.applyStagedRestore();
      db = newFileTestAppDatabase(documentsFile('ledgerly.sqlite'));
      repo = BackupRepository(
        db,
        DriftUserPreferencesRepository(db),
        auth,
        drive,
        files,
        appVersion: () async => '0.10.4',
        clock: () => now,
      );
      driveFiles = [
        _file('theirs', deviceId: 'theirs'),
        _file('my-old', deviceId: 'mine', createdAt: previous),
      ];
      await repo.backUp();
      verifyNever(() => drive.delete(any(), any()));
    });

    test('the staged file has no pending_backup_at, neither the backup\'s '
        'nor this device\'s', () async {
      await prefs.setPendingBackupAt(_t0.subtract(const Duration(hours: 1)));
      await putBackup('b');

      await repo.stageRestore(_backup('b', deviceId: 'theirs'));

      expect(await readStaged((staged) => staged.getPendingBackupAt()), isNull);
    });

    test('a device without an id gets one in the staged file only', () async {
      await putBackup('b');

      await repo.stageRestore(_backup('b', deviceId: 'theirs'));

      expect(await prefs.getDeviceId(), isNull);
      expect(
        await readStaged((staged) => staged.getDeviceId()),
        matches(uuidV4),
      );
    });

    test('a device that never set a frequency keeps the backup\'s', () async {
      await prefs.setBackupFrequency(BackupFrequency.daily);
      await putBackup('b');
      await db.customStatement(
        "DELETE FROM user_preferences WHERE key = 'backup_frequency'",
      );

      await repo.stageRestore(_backup('b', deviceId: 'theirs'));

      expect(
        await readStaged((staged) => staged.getBackupFrequency()),
        BackupFrequency.daily,
      );
    });

    test('after a restore, a daily backup is due 20 hours later', () async {
      await prefs.setBackupFrequency(BackupFrequency.daily);
      await putBackup('b');

      await repo.stageRestore(_backup('b', deviceId: 'theirs'));

      Future<bool> isDueAt(DateTime at) => readStaged(
        (staged) => BackupRepository(
          db,
          staged,
          auth,
          drive,
          files,
          appVersion: () async => '0.10.4',
          clock: () => at,
        ).isDue(),
      );
      expect(await isDueAt(_t0), isFalse);
      expect(await isDueAt(_t0.add(const Duration(hours: 20))), isTrue);
    });

    test('a newer schema is newerSchema, staging nothing and keeping local '
        'data and this device\'s id', () async {
      await seedRepositoryFixtures(db);
      await prefs.setDeviceId('mine');
      await putBackup('newer', userVersion: db.schemaVersion + 1);
      final before = await _dump(db);

      await expectLater(
        repo.stageRestore(_backup('newer', deviceId: 'theirs')),
        _failsWith(BackupFailure.newerSchema),
      );
      expectNothingStaged();
      expect(await _dump(db), before);
      expect(await prefs.getDeviceId(), 'mine');
    });

    // Bootstrap reads these before the first frame, so one it cannot decode
    // would leave a blank app after the swap. A new theme from a newer
    // Ledgerly is the realistic case; '{}' stands in for the rest.
    for (final MapEntry(:key, :value) in const {
      'theme_mode': '"sepia"',
      'locale': '{}',
      'splash_enabled': '{}',
      'splash_start_date': '{}',
      'first_run_completed': '{}',
      'default_currency': '{}',
    }.entries) {
      test('a $key this version cannot read is newerSchema, staging '
          'nothing', () async {
        await putBackup('b');
        await attached(
          '${remote.path}/b',
          () => db.customStatement(
            'INSERT OR REPLACE INTO f.user_preferences (key, value) '
            'VALUES (?, ?)',
            [key, value],
          ),
        );

        await expectLater(
          repo.stageRestore(_backup('b', deviceId: 'theirs')),
          _failsWith(BackupFailure.newerSchema),
        );
        expectNothingStaged();
      });
    }

    test('junk bytes are corrupt', () async {
      File('${remote.path}/junk').writeAsStringSync('not a database ' * 512);

      await expectLater(
        repo.stageRestore(_backup('junk', deviceId: 'theirs')),
        _failsWith(BackupFailure.corrupt),
      );
      expectNothingStaged();
    });

    test('an empty file is corrupt', () async {
      File('${remote.path}/empty').writeAsBytesSync([]);

      await expectLater(
        repo.stageRestore(_backup('empty', deviceId: 'theirs')),
        _failsWith(BackupFailure.corrupt),
      );
      expectNothingStaged();
    });

    test('user_version 0 is corrupt', () async {
      await putBackup('zero', userVersion: 0);

      await expectLater(
        repo.stageRestore(_backup('zero', deviceId: 'theirs')),
        _failsWith(BackupFailure.corrupt),
      );
      expectNothingStaged();
    });

    test(
      'a hot journal left beside the part does not change the staged rows',
      () async {
        await prefs.setDefaultCurrency('TWD');
        await putBackup('b');
        // Another file, with another default currency, leaves a hot journal
        // holding its own pages: a copy taken mid-transaction with
        // synchronous off, as a process killed during a write would leave.
        await prefs.setDefaultCurrency('JPY');
        final other = '${tmp.path}/other.sqlite';
        await db.customStatement('VACUUM INTO ?', [other]);
        await attached(other, () async {
          await db.customStatement('PRAGMA f.synchronous = OFF');
          await db.transaction(() async {
            await db.customStatement(
              "UPDATE f.user_preferences SET value = '\"USD\"' "
              "WHERE key = 'default_currency'",
            );
            File('$other-journal').copySync(
              documentsFile('ledgerly.sqlite.restore.part-journal').path,
            );
          });
        });

        await repo.stageRestore(_backup('b', deviceId: 'theirs'));

        expect(
          await readStaged((staged) => staged.getDefaultCurrency()),
          'TWD',
        );
      },
    );

    test('an older backup is migrated before it is staged', () async {
      final older = v7.DatabaseAtV7(NativeDatabase.memory());
      await older.customStatement('VACUUM INTO ?', ['${remote.path}/v7']);
      await older.close();

      await repo.stageRestore(_backup('v7', deviceId: 'theirs'));

      final staged = documentsFile('ledgerly.sqlite.restore').path;
      final (version, checks) = await attached(
        staged,
        () async => (
          (await db.customSelect('PRAGMA f.user_version').getSingle())
              .read<int>('user_version'),
          [
            for (final row
                in await db.customSelect('PRAGMA f.quick_check').get())
              row.read<String>('quick_check'),
          ],
        ),
      );
      expect(version, db.schemaVersion);
      expect(checks, ['ok']);
    });

    test(
      'another account\'s token is notAuthorized, with no download',
      () async {
        await putBackup('b');
        when(() => drive.accountEmail(_token))
            .thenAnswer((_) async => 'other@example.com');

        await expectLater(
          repo.stageRestore(_backup('b', deviceId: 'theirs')),
          _failsWith(BackupFailure.notAuthorized),
        );
        verify(() => drive.accountEmail(_token)).called(1);
        verifyNoMoreInteractions(drive);
        expectNothingStaged();
      },
    );

    test('a download cut off mid-transfer is noNetwork, with nothing '
        'staged and this device\'s id kept', () async {
      await prefs.setDeviceId('mine');
      when(() => drive.download(_token, any(), any())).thenThrow(
        _cutOff(const HttpException('Connection closed while receiving data')),
      );

      await expectLater(
        repo.stageRestore(_backup('b', deviceId: 'theirs')),
        _failsWith(BackupFailure.noNetwork),
      );
      expectNothingStaged();
      expect(await prefs.getDeviceId(), 'mine');
    });
  });

  group('connect', () {
    const picked = 'picked@example.com';
    final restorable = _file('restorable', deviceId: 'theirs', createdAt: _t0);

    setUp(() async {
      await prefs.setBackupAccountEmail(null);
      when(() => auth.connect()).thenAnswer((_) async => picked);
      when(() => drive.accountEmail(_token)).thenAnswer((_) async => picked);
    });

    test(
      'a cancelled picker is null, writing nothing and calling no Drive',
      () async {
        when(() => auth.connect()).thenAnswer((_) async => null);

        expect(await repo.connect(), isNull);
        expect(await prefs.getBackupAccountEmail(), isNull);
        verifyZeroInteractions(drive);
      },
    );

    test('writes the email before it lists the account', () async {
      String? storedWhenListed;
      when(() => drive.list(_token)).thenAnswer((_) async {
        storedWhenListed = await prefs.getBackupAccountEmail();
        return [];
      });

      expect(await repo.connect(), isNull);
      expect(storedWhenListed, picked);
    });

    test('with no last backup and no transactions, offers the newest '
        'restorable backup', () async {
      driveFiles = [
        _file(
          'older',
          deviceId: 'theirs',
          createdAt: _t0.subtract(const Duration(days: 1)),
        ),
        restorable,
      ];

      expect((await repo.connect())?.id, 'restorable');
    });

    test('with no last backup and a transaction, offers nothing', () async {
      final fixtures = await seedRepositoryFixtures(db);
      await _insertTransaction(db, 1, fixtures);
      driveFiles = [restorable];

      expect(await repo.connect(), isNull);
    });

    test('offers the newest backup created after the last one', () async {
      await prefs.setLastBackupAt(_t0.subtract(const Duration(hours: 1)));
      driveFiles = [restorable];

      expect((await repo.connect())?.id, 'restorable');
    });

    test('a newest backup that is not restorable offers nothing, even with '
        'an older one that is', () async {
      await prefs.setLastBackupAt(_t0.subtract(const Duration(days: 2)));
      driveFiles = [
        _file(
          'newer-schema',
          deviceId: 'theirs',
          createdAt: _t0,
          schemaVersion: '${db.schemaVersion + 1}',
        ),
        _file(
          'older',
          deviceId: 'theirs',
          createdAt: _t0.subtract(const Duration(days: 1)),
        ),
      ];

      expect(await repo.connect(), isNull);
    });

    test('backups created at or before the last one offer nothing', () async {
      await prefs.setLastBackupAt(_t0);
      driveFiles = [
        restorable,
        _file(
          'older',
          deviceId: 'theirs',
          createdAt: _t0.subtract(const Duration(days: 1)),
        ),
      ];

      expect(await repo.connect(), isNull);
    });

    test(
      'an offline listing is noNetwork, with the email still stored',
      () async {
        when(() => drive.list(_token)).thenThrow(_offline());

        await expectLater(repo.connect(), _failsWith(BackupFailure.noNetwork));
        expect(await prefs.getBackupAccountEmail(), picked);
      },
    );
  });

  group('disconnect', () {
    setUp(() async {
      await prefs.setBackupFrequency(BackupFrequency.daily);
      when(() => auth.signOut()).thenAnswer((_) async {});
    });

    test('clears the email and turns backup off, then signs out, with no '
        'network', () async {
      when(() => auth.signOut()).thenAnswer((_) async {
        expect(await prefs.getBackupAccountEmail(), isNull);
        expect(await prefs.getBackupFrequency(), BackupFrequency.off);
      });

      await repo.disconnect();

      verify(() => auth.signOut()).called(1);
      verifyNever(() => auth.accessToken());
      verifyZeroInteractions(drive);
    });

    test('a failing sign-out rethrows, already disconnected', () async {
      when(() => auth.signOut())
          .thenThrow(PlatformException(code: 'Clear Failed'));

      await expectLater(repo.disconnect(), throwsA(isA<PlatformException>()));
      expect(await prefs.getBackupAccountEmail(), isNull);
      expect(await prefs.getBackupFrequency(), BackupFrequency.off);
    });
  });

  group('delete', () {
    test('deletes the backup by its file id', () async {
      await repo.delete(_backup('b', deviceId: 'theirs'));

      verify(() => drive.delete(_token, 'b')).called(1);
    });

    test(
      'another account\'s token is notAuthorized, deleting nothing',
      () async {
        when(() => drive.accountEmail(_token))
            .thenAnswer((_) async => 'other@example.com');

        await expectLater(
          repo.delete(_backup('b', deviceId: 'theirs')),
          _failsWith(BackupFailure.notAuthorized),
        );
        verifyNever(() => drive.delete(any(), any()));
      },
    );
  });
}
