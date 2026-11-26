import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerly/data/services/database_file_service.dart';

void main() {
  late Directory documents;
  late Directory cache;
  late DatabaseFileService service;

  setUp(() {
    documents = Directory.systemTemp.createTempSync('database_file_service');
    cache = Directory.systemTemp.createTempSync('database_file_service_cache');
    service = DatabaseFileService(
      documentsDirectory: () async => documents,
      temporaryDirectory: () async => cache,
    );
  });

  tearDown(() {
    documents.deleteSync(recursive: true);
    cache.deleteSync(recursive: true);
  });

  File file(String name) => File('${documents.path}/$name');

  test('databasePath is <documents>/ledgerly.sqlite', () async {
    expect(await service.databasePath(), '${documents.path}/ledgerly.sqlite');
  });

  group('applyStagedRestore', () {
    test('without a staged file, keeps the database and journal', () async {
      file('ledgerly.sqlite').writeAsBytesSync([1]);
      file('ledgerly.sqlite-journal').writeAsBytesSync([3]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite-journal').readAsBytesSync(), [3]);
    });

    test('moves a staged file over the database', () async {
      file('ledgerly.sqlite').writeAsBytesSync([1]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
      expect(file('ledgerly.sqlite.restore').existsSync(), isFalse);
    });

    test('with a staged file, deletes the old journal', () async {
      file('ledgerly.sqlite').writeAsBytesSync([1]);
      file('ledgerly.sqlite-journal').writeAsBytesSync([3]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite-journal').existsSync(), isFalse);
      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
      expect(file('ledgerly.sqlite.restore').existsSync(), isFalse);
    });

    test('deletes the journal before it renames the staged file', () async {
      // A directory at the database path makes the rename fail, standing in
      // for a process that dies between the two steps.
      Directory('${documents.path}/ledgerly.sqlite').createSync();
      file('ledgerly.sqlite-journal').writeAsBytesSync([3]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);

      await expectLater(
        service.applyStagedRestore(),
        throwsA(isA<FileSystemException>()),
      );

      expect(file('ledgerly.sqlite-journal').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.restore').existsSync(), isTrue);
    });
  });

  test('snapshotFile is <cache>/ledgerly-backup.sqlite, '
      'with a leftover deleted', () async {
    final leftover = File('${cache.path}/ledgerly-backup.sqlite')
      ..writeAsBytesSync([1]);

    final snapshot = await service.snapshotFile();

    expect(snapshot.path, leftover.path);
    expect(snapshot.existsSync(), isFalse);
  });

  test('restoreDownloadFile is <documents>/ledgerly.sqlite.restore.part, '
      'with a leftover part and its journal deleted', () async {
    file('ledgerly.sqlite.restore.part').writeAsBytesSync([1]);
    file('ledgerly.sqlite.restore.part-journal').writeAsBytesSync([2]);

    final part = await service.restoreDownloadFile();

    expect(part.path, file('ledgerly.sqlite.restore.part').path);
    expect(part.existsSync(), isFalse);
    expect(file('ledgerly.sqlite.restore.part-journal').existsSync(), isFalse);
  });

  test('restoreDownloadFile without leftovers', () async {
    final part = await service.restoreDownloadFile();

    expect(part.path, file('ledgerly.sqlite.restore.part').path);
  });

  test('stageRestore renames the part to ledgerly.sqlite.restore', () async {
    file('ledgerly.sqlite.restore.part').writeAsBytesSync([2, 2]);

    await service.stageRestore();

    expect(file('ledgerly.sqlite.restore').readAsBytesSync(), [2, 2]);
    expect(file('ledgerly.sqlite.restore.part').existsSync(), isFalse);
  });
}
