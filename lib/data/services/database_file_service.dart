import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Owns the database file and the restore file staged beside it.
///
/// The directory getter defaults to the `path_provider` function as a
/// `const` tear-off, so bootstrap can write `const DatabaseFileService()`.
/// Paths are joined by hand because `path` is not a direct dependency.
class const DatabaseFileService({
  final Future<Directory> Function() _documentsDirectory =
      getApplicationDocumentsDirectory,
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
}
