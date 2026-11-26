import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Owns every database file path: the database, the backup snapshot, and
/// the restore file downloaded and staged beside the database.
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

  /// Replaces the database with a staged `ledgerly.sqlite.restore`, if one
  /// exists. Bootstrap awaits it before it constructs `AppDatabase`.
  ///
  /// The old file's `-journal` is deleted first: SQLite would roll a hot
  /// journal back into the restored file on its first open and corrupt
  /// it. If the process dies before the rename, the next start repeats
  /// both steps.
  Future<void> applyStagedRestore() async {
    final path = await databasePath();
    final staged = File('$path.restore');
    if (!await staged.exists()) return;
    final journal = File('$path-journal');
    if (await journal.exists()) await journal.delete();
    await staged.rename(path);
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
