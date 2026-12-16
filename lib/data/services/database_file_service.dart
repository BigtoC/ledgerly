import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Owns every database file path: the database, the backup snapshot, the
/// restore file downloaded and staged beside the database, and the old
/// database (`.old`, `.old-journal`) kept until a restore is confirmed.
///
/// The directory getters default to the `path_provider` functions as
/// `const` tear-offs, so bootstrap can write `const DatabaseFileService()`.
/// Paths are joined by hand because `path` is not a direct dependency.
class const DatabaseFileService({
  final Future<Directory> Function() _documentsDirectory =
      getApplicationDocumentsDirectory,
  final Future<Directory> Function() _temporaryDirectory =
      getTemporaryDirectory,
}) {
  /// `<documents>/ledgerly.sqlite`, the file bootstrap opens. It is the
  /// path `drift_flutter` used by default, so no data moved.
  Future<String> databasePath() async =>
      '${(await _documentsDirectory()).path}/ledgerly.sqlite';

  /// Swaps a staged `ledgerly.sqlite.restore` in as the database, if one
  /// exists, keeping the old file as `ledgerly.sqlite.old` until
  /// bootstrap confirms the restore with [deleteOldDatabase] or undoes it
  /// with [rollBackRestore]. Bootstrap awaits it before it opens
  /// `AppDatabase`.
  ///
  /// The old file's `-journal` moves first, to `ledgerly.sqlite.old-journal`:
  /// a hot journal stays paired with its own database, and SQLite cannot
  /// roll it into the restored file. Every step is repeated or skipped
  /// safely if the process died during an earlier start:
  ///
  /// - `.restore` beside the database: move the journal, then the
  ///   database, then `.restore`.
  /// - `.restore` and `.old` with no database: rename `.restore`.
  /// - `.old` with no database and no `.restore`: a rollback was
  ///   interrupted, so finish it.
  /// - `.old` beside the database: an unconfirmed restore, left for
  ///   bootstrap to confirm or roll back.
  Future<void> applyStagedRestore() async {
    final path = await databasePath();
    final database = File(path);
    final staged = File('$path.restore');
    if (await staged.exists()) {
      if (await database.exists()) {
        final journal = File('$path-journal');
        if (await journal.exists()) await journal.rename('$path.old-journal');
        await database.rename('$path.old');
      }
      await staged.rename(path);
    } else if (!await database.exists()) {
      await rollBackRestore();
    }
  }

  /// Puts `ledgerly.sqlite.old` and its journal back as the database, and
  /// deletes the restored file, its journal and any `.restore` a failed
  /// swap left. Reports false, and changes nothing, if there is no `.old`.
  ///
  /// The restored file and its journal are deleted only while the
  /// restored file exists. Once it is gone, a `-journal` can only be the
  /// old file's, moved back by an interrupted rollback. The order relies
  /// on POSIX `unlink` and `rename`, which work while Drift's isolate
  /// still holds the closed file.
  Future<bool> rollBackRestore() async {
    final path = await databasePath();
    final old = File('$path.old');
    if (!await old.exists()) return false;
    final database = File(path);
    if (await database.exists()) {
      await _deleted(File('$path-journal'));
      await database.delete();
    }
    await _deleted(File('$path.restore'));
    final oldJournal = File('$path.old-journal');
    if (await oldJournal.exists()) await oldJournal.rename('$path-journal');
    await old.rename(path);
    return true;
  }

  /// Confirms a restore by deleting `ledgerly.sqlite.old`. The journal goes
  /// first, so a stale one is never paired with a later restore's `.old`.
  Future<void> deleteOldDatabase() async {
    final path = await databasePath();
    await _deleted(File('$path.old-journal'));
    await _deleted(File('$path.old'));
  }

  /// `<cache>/ledgerly-backup.sqlite`, where a backup's `VACUUM INTO`
  /// writes. A file a killed process left there is deleted first, because
  /// `VACUUM INTO` refuses an existing file.
  Future<File> snapshotFile() async => _deleted(
    File('${(await _temporaryDirectory()).path}/ledgerly-backup.sqlite'),
  );

  /// `<documents>/ledgerly.sqlite.restore.part`, where a restore
  /// downloads. A leftover `.part` and its `-journal` are deleted first: a
  /// stale hot journal would be rolled into the new download when it is
  /// attached.
  Future<File> restoreDownloadFile() async {
    final part = File('${await databasePath()}.restore.part');
    await _deleted(File('${part.path}-journal'));
    return _deleted(part);
  }

  /// Renames the checked `.restore.part` to `ledgerly.sqlite.restore`,
  /// which [applyStagedRestore] swaps in on the next start.
  Future<void> stageRestore() async {
    final path = await databasePath();
    await File('$path.restore.part').rename('$path.restore');
  }

  static Future<File> _deleted(File file) async {
    if (await file.exists()) await file.delete();
    return file;
  }
}
