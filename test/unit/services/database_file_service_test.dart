import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerly/data/services/database_file_service.dart';

void main() {
  late Directory documents;
  late DatabaseFileService service;

  setUp(() {
    documents = Directory.systemTemp.createTempSync('database_file_service');
    service = DatabaseFileService(documentsDirectory: () async => documents);
  });

  tearDown(() => documents.deleteSync(recursive: true));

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
}
