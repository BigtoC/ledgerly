import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerly/data/services/google_drive_service.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

const _token = 'tok';

Response<Object?> _ok(Object? data) => Response<Object?>(
  data: data,
  statusCode: 200,
  requestOptions: RequestOptions(),
);

/// Every Drive request carries the token as a Bearer header, never as an
/// `access_token` query parameter.
void _expectBearer(Object? options, Object? queryParameters) {
  expect(
    (options! as Options).headers,
    containsPair('Authorization', 'Bearer $_token'),
  );
  expect(
    (queryParameters as Map<String, dynamic>?)?.keys,
    isNot(contains('access_token')),
  );
}

void main() {
  late MockDio dio;
  late GoogleDriveService service;

  setUp(() {
    dio = MockDio();
    service = GoogleDriveService(dio);
  });

  void stubGet(Object? Function() body) {
    when(
      () => dio.get<Object?>(
        any(),
        queryParameters: any(named: 'queryParameters'),
        options: any(named: 'options'),
      ),
    ).thenAnswer((_) async => _ok(body()));
  }

  List<dynamic> verifyGet() => verify(
    () => dio.get<Object?>(
      captureAny(),
      queryParameters: captureAny(named: 'queryParameters'),
      options: captureAny(named: 'options'),
    ),
  ).captured;

  group('accountEmail', () {
    test('returns user.emailAddress from about.get', () async {
      stubGet(
        () => {
          'user': {'emailAddress': 'a@example.com'},
        },
      );

      expect(await service.accountEmail(_token), 'a@example.com');

      final captured = verifyGet();
      expect(captured[0], 'https://www.googleapis.com/drive/v3/about');
      expect(captured[1], {'fields': 'user(emailAddress)'});
      _expectBearer(captured[2], captured[1]);
    });

    test('throws FormatException when the user has no emailAddress', () {
      stubGet(() => {'user': <String, Object?>{}});

      expect(service.accountEmail(_token), throwsFormatException);
    });
  });

  group('list', () {
    test('lists appDataFolder, parsing string sizes and skipping malformed '
        'entries', () async {
      stubGet(
        () => {
          'files': [
            {
              'id': 'a',
              'size': '12',
              'appProperties': {'device_id': 'd1', 'schema_version': '8'},
            },
            {'id': 'b', 'size': '7'},
            {'size': '5'},
            {'id': 'c'},
            {'id': 'd', 'size': 'big'},
            'not a map',
          ],
        },
      );

      final files = await service.list(_token);

      // Record == compares the maps by identity, so check fields apart.
      expect(files.map((f) => (f.id, f.size)), [('a', 12), ('b', 7)]);
      expect(files.map((f) => f.appProperties), [
        {'device_id': 'd1', 'schema_version': '8'},
        <String, String>{},
      ]);
      final captured = verifyGet();
      expect(captured[0], 'https://www.googleapis.com/drive/v3/files');
      expect(captured[1], {
        'spaces': 'appDataFolder',
        'fields': 'nextPageToken,files(id,size,appProperties)',
        'pageSize': 1000,
      });
      _expectBearer(captured[2], captured[1]);
    });

    test('concatenates pages, sending the previous nextPageToken', () async {
      final pages = [
        {
          'nextPageToken': 'p2',
          'files': [
            {'id': 'a', 'size': '1'},
          ],
        },
        {
          'files': [
            {'id': 'b', 'size': '2'},
          ],
        },
      ];
      stubGet(() => pages.removeAt(0));

      final files = await service.list(_token);

      expect(files.map((f) => f.id), ['a', 'b']);
      final captured = verifyGet();
      expect(captured[1], isNot(contains('pageToken')));
      expect(captured[4], containsPair('pageToken', 'p2'));
      _expectBearer(captured[5], captured[4]);
    });
  });

  group('upload', () {
    const session =
        'https://www.googleapis.com/upload/drive/v3/files?upload_id=x';
    late File file;

    setUp(() {
      final dir = Directory.systemTemp.createTempSync('google_drive_service');
      addTearDown(() => dir.deleteSync(recursive: true));
      file = File('${dir.path}/ledgerly-backup.sqlite')
        ..writeAsBytesSync([1, 2, 3]);
      when(
        () => dio.post<Object?>(
          any(),
          data: any(named: 'data'),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Object?>(
          statusCode: 200,
          headers: Headers.fromMap({
            'location': [session],
          }),
          requestOptions: RequestOptions(),
        ),
      );
    });

    void stubPut(Object? body) => when(
      () => dio.put<Object?>(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer((_) async => _ok(body));

    test('starts a resumable session, PUTs the file to its Location and '
        'returns the id and size', () async {
      stubPut({'id': 'new', 'size': '3'});

      final uploaded = await service.upload(_token, file, {'device_id': 'd1'});

      expect(uploaded, (id: 'new', size: 3));
      final post = verify(
        () => dio.post<Object?>(
          captureAny(),
          data: captureAny(named: 'data'),
          queryParameters: captureAny(named: 'queryParameters'),
          options: captureAny(named: 'options'),
        ),
      ).captured;
      expect(post[0], 'https://www.googleapis.com/upload/drive/v3/files');
      expect(post[1], {
        'name': 'ledgerly.sqlite',
        'parents': ['appDataFolder'],
        'appProperties': {'device_id': 'd1'},
      });
      expect(post[2], {'uploadType': 'resumable', 'fields': 'id,size'});
      _expectBearer(post[3], post[2]);
      expect(
        (post[3] as Options).headers,
        allOf(
          containsPair('X-Upload-Content-Type', 'application/vnd.sqlite3'),
          containsPair('X-Upload-Content-Length', 3),
        ),
      );
      final put = verify(
        () => dio.put<Object?>(
          captureAny(),
          data: captureAny(named: 'data'),
          queryParameters: captureAny(named: 'queryParameters'),
          options: captureAny(named: 'options'),
        ),
      ).captured;
      expect(put[0], session);
      expect(await (put[1] as Stream<List<int>>).expand((b) => b).toList(), [
        1,
        2,
        3,
      ]);
      _expectBearer(put[3], put[2]);
      expect((put[3] as Options).headers, containsPair('Content-Length', 3));
      verifyNever(
        () => dio.get<Object?>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      );
    });

    test('bounds the PUT\'s send time: 60 s plus 1 s per 16 KiB', () async {
      file.writeAsBytesSync(List.filled(4 * 16384, 0));
      stubPut({'id': 'new', 'size': '${4 * 16384}'});

      await service.upload(_token, file, {'device_id': 'd1'});

      final options = verify(
        () => dio.put<Object?>(
          any(),
          data: any(named: 'data'),
          options: captureAny(named: 'options'),
        ),
      ).captured.single;
      expect((options as Options).sendTimeout, const Duration(seconds: 64));
    });

    test('waits up to 60 s for the PUT\'s response once the bytes are sent, '
        'not the shared client\'s 10 s', () async {
      stubPut({'id': 'new', 'size': '3'});

      await service.upload(_token, file, {'device_id': 'd1'});

      final options = verify(
        () => dio.put<Object?>(
          any(),
          data: any(named: 'data'),
          options: captureAny(named: 'options'),
        ),
      ).captured.single;
      expect((options as Options).receiveTimeout, const Duration(seconds: 60));
    });

    test(
      'reads the size with files.get when the PUT response has none',
      () async {
        stubPut({'id': 'new'});
        stubGet(() => {'size': '3'});

        final uploaded = await service.upload(_token, file, {
          'device_id': 'd1',
        });

        expect(uploaded, (id: 'new', size: 3));
        final captured = verifyGet();
        expect(captured[0], 'https://www.googleapis.com/drive/v3/files/new');
        expect(captured[1], {'fields': 'size'});
        _expectBearer(captured[2], captured[1]);
      },
    );
  });

  test(
    'download saves alt=media to the path and deletes it on error',
    () async {
      when(
        () => dio.download(
          any(),
          any<String>(),
          queryParameters: any(named: 'queryParameters'),
          deleteOnError: any(named: 'deleteOnError'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => _ok(null));

      await service.download(_token, 'f1', '/tmp/ledgerly.sqlite.restore.part');

      final options = verify(
        () => dio.download(
          'https://www.googleapis.com/drive/v3/files/f1',
          '/tmp/ledgerly.sqlite.restore.part',
          queryParameters: {'alt': 'media'},
          deleteOnError: true,
          options: captureAny(named: 'options'),
        ),
      ).captured.single;
      _expectBearer(options, {'alt': 'media'});
    },
  );

  test('delete accepts 2xx and 404 and rejects other statuses', () async {
    when(() => dio.delete<Object?>(any(), options: any(named: 'options')))
        .thenAnswer((_) async => _ok(null));

    await service.delete(_token, 'f1');

    final options = verify(
      () => dio.delete<Object?>(
        'https://www.googleapis.com/drive/v3/files/f1',
        queryParameters: null,
        options: captureAny(named: 'options'),
      ),
    ).captured.single;
    _expectBearer(options, null);
    final validateStatus = (options as Options).validateStatus!;
    expect(validateStatus(204), isTrue);
    expect(validateStatus(404), isTrue);
    expect(validateStatus(500), isFalse);
    expect(validateStatus(403), isFalse);
  });

  test('delete rethrows the DioException for a 500', () {
    final requestOptions = RequestOptions();
    when(() => dio.delete<Object?>(any(), options: any(named: 'options')))
        .thenAnswer(
          (_) async => throw DioException.badResponse(
            statusCode: 500,
            requestOptions: requestOptions,
            response: Response(statusCode: 500, requestOptions: requestOptions),
          ),
        );

    expect(service.delete(_token, 'f1'), throwsA(isA<DioException>()));
  });
}
