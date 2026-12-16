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

    test('moves a staged file over the database and keeps the old one as '
        '.old', () async {
      file('ledgerly.sqlite').writeAsBytesSync([1]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
      expect(file('ledgerly.sqlite.old').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite.restore').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.old-journal').existsSync(), isFalse);
    });

    test('keeps the old journal paired with the old file', () async {
      file('ledgerly.sqlite').writeAsBytesSync([1]);
      file('ledgerly.sqlite-journal').writeAsBytesSync([3]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite-journal').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.old-journal').readAsBytesSync(), [3]);
      expect(file('ledgerly.sqlite.old').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
    });

    test('moves the journal before the database, so a swap stopped between '
        'them leaves no old journal beside the restored file', () async {
      file('ledgerly.sqlite').writeAsBytesSync([1]);
      file('ledgerly.sqlite-journal').writeAsBytesSync([3]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);
      // A non-empty directory at the journal's target makes that rename
      // fail, standing in for a process that dies at that point.
      final blocker = Directory('${documents.path}/ledgerly.sqlite.old-journal')
        ..createSync();
      file('ledgerly.sqlite.old-journal/x').writeAsBytesSync([0]);

      await expectLater(
        service.applyStagedRestore(),
        throwsA(isA<FileSystemException>()),
      );
      blocker.deleteSync(recursive: true);
      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
      expect(file('ledgerly.sqlite-journal').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.old-journal').readAsBytesSync(), [3]);
      expect(file('ledgerly.sqlite.old').readAsBytesSync(), [1]);
    });

    test('finishes a swap stopped after the journal moved', () async {
      file('ledgerly.sqlite').writeAsBytesSync([1]);
      file('ledgerly.sqlite.old-journal').writeAsBytesSync([3]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite.old-journal').readAsBytesSync(), [3]);
      expect(file('ledgerly.sqlite.old').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
    });

    test('finishes a swap stopped after the old file moved (.restore and '
        '.old, no database)', () async {
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);
      file('ledgerly.sqlite.old-journal').writeAsBytesSync([3]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
      expect(file('ledgerly.sqlite.old').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite.old-journal').readAsBytesSync(), [3]);
      expect(file('ledgerly.sqlite.restore').existsSync(), isFalse);
    });

    test('finishes a rollback stopped after the restored file was deleted '
        '(.old, no database)', () async {
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);
      file('ledgerly.sqlite.old-journal').writeAsBytesSync([3]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite-journal').readAsBytesSync(), [3]);
      expect(file('ledgerly.sqlite.old').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.old-journal').existsSync(), isFalse);
    });

    test('finishes a rollback stopped after the journal moved back, keeping '
        'that journal', () async {
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);
      file('ledgerly.sqlite-journal').writeAsBytesSync([3]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite-journal').readAsBytesSync(), [3]);
      expect(file('ledgerly.sqlite.old').existsSync(), isFalse);
    });

    test('leaves a leftover .old beside the database for start() to '
        'confirm', () async {
      file('ledgerly.sqlite').writeAsBytesSync([2, 2]);
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);

      await service.applyStagedRestore();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
      expect(file('ledgerly.sqlite.old').readAsBytesSync(), [1]);
    });
  });

  group('rollBackRestore', () {
    test('without .old, reports false and touches nothing', () async {
      file('ledgerly.sqlite').writeAsBytesSync([2, 2]);
      file('ledgerly.sqlite-journal').writeAsBytesSync([4]);

      expect(await service.rollBackRestore(), isFalse);

      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
      expect(file('ledgerly.sqlite-journal').readAsBytesSync(), [4]);
    });

    test('puts the old file and its journal back over the restored file '
        'and its journal', () async {
      file('ledgerly.sqlite').writeAsBytesSync([2, 2]);
      file('ledgerly.sqlite-journal').writeAsBytesSync([4]);
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);
      file('ledgerly.sqlite.old-journal').writeAsBytesSync([3]);

      expect(await service.rollBackRestore(), isTrue);

      expect(file('ledgerly.sqlite').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite-journal').readAsBytesSync(), [3]);
      expect(file('ledgerly.sqlite.old').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.old-journal').existsSync(), isFalse);
    });

    test('without journals, puts the old file back', () async {
      file('ledgerly.sqlite').writeAsBytesSync([2, 2]);
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);

      expect(await service.rollBackRestore(), isTrue);

      expect(file('ledgerly.sqlite').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite-journal').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.old').existsSync(), isFalse);
    });

    test('deletes the restored file\'s journal when the old file has '
        'none', () async {
      file('ledgerly.sqlite').writeAsBytesSync([2, 2]);
      file('ledgerly.sqlite-journal').writeAsBytesSync([4]);
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);

      expect(await service.rollBackRestore(), isTrue);

      expect(file('ledgerly.sqlite').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite-journal').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.old').existsSync(), isFalse);
    });

    test('after a swap that failed to rename .restore, deletes it', () async {
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);
      file('ledgerly.sqlite.restore').writeAsBytesSync([2, 2]);

      expect(await service.rollBackRestore(), isTrue);

      expect(file('ledgerly.sqlite').readAsBytesSync(), [1]);
      expect(file('ledgerly.sqlite.restore').existsSync(), isFalse);
    });
  });

  group('deleteOldDatabase', () {
    test('deletes .old and its journal', () async {
      file('ledgerly.sqlite').writeAsBytesSync([2, 2]);
      file('ledgerly.sqlite.old').writeAsBytesSync([1]);
      file('ledgerly.sqlite.old-journal').writeAsBytesSync([3]);

      await service.deleteOldDatabase();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
      expect(file('ledgerly.sqlite.old').existsSync(), isFalse);
      expect(file('ledgerly.sqlite.old-journal').existsSync(), isFalse);
    });

    test('without .old, does nothing', () async {
      file('ledgerly.sqlite').writeAsBytesSync([2, 2]);

      await service.deleteOldDatabase();

      expect(file('ledgerly.sqlite').readAsBytesSync(), [2, 2]);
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
