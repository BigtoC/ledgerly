import 'dart:io';

import 'package:dio/dio.dart';

/// One file in the app's `appDataFolder`: its Drive id, its byte count
/// and its `appProperties`.
typedef DriveFile = ({String id, int size, Map<String, String> appProperties});

/// Drive v3 REST calls for the app's hidden `appDataFolder`, over the
/// shared [Dio].
///
/// Every request sends the access token as an `Authorization: Bearer`
/// header, never as an `access_token` query parameter, and never through
/// an interceptor on the shared client, which would also send it with the
/// FX and GitHub requests. Returns records, because the
/// `services_forbid_upstream_and_siblings` import rule forbids this layer
/// from importing models or repositories. Throws [DioException] on
/// network or HTTP errors, and [FormatException] when `about.get` or the
/// upload comes back without the fields it needs; [list] skips entries it
/// cannot parse. Logs nothing.
class GoogleDriveService(final Dio _dio) {
  static const String _files = 'https://www.googleapis.com/drive/v3/files';
  static const String _upload =
      'https://www.googleapis.com/upload/drive/v3/files';

  static Options _auth(
    String token, [
    Map<String, Object> headers = const {},
  ]) => Options(headers: {'Authorization': 'Bearer $token', ...headers});

  /// The token's account, from `about.get`, for the account check (D-19).
  Future<String> accountEmail(String token) async {
    final response = await _dio.get<Object?>(
      'https://www.googleapis.com/drive/v3/about',
      queryParameters: {'fields': 'user(emailAddress)'},
      options: _auth(token),
    );
    return switch (response.data) {
      {'user': {'emailAddress': final String email}} => email,
      _ => throw const FormatException('about.get returned no emailAddress'),
    };
  }

  /// Every file in `appDataFolder`, following `nextPageToken` until Drive
  /// sends none: a page may hold fewer than `pageSize` files even when
  /// more exist. Drive sends `size` as a JSON string (int64); entries
  /// without an id or a numeric size are skipped, and a file without
  /// `appProperties` gets an empty map.
  Future<List<DriveFile>> list(String token) async {
    final files = <DriveFile>[];
    String? pageToken;
    do {
      final response = await _dio.get<Object?>(
        _files,
        queryParameters: {
          'spaces': 'appDataFolder',
          'fields': 'nextPageToken,files(id,size,appProperties)',
          'pageSize': 1000,
          'pageToken': ?pageToken,
        },
        options: _auth(token),
      );
      final body = response.data;
      files.addAll([
        if (body case {'files': final List<Object?> page})
          for (final file in page)
            if (file case {'id': final String id, 'size': final String size})
              if (int.tryParse(size) case final bytes?)
                (
                  id: id,
                  size: bytes,
                  appProperties: {
                    if (file case {
                      'appProperties': final Map<String, Object?> props,
                    })
                      for (final MapEntry(:key, :value) in props.entries)
                        if (value case final String text) key: text,
                  },
                ),
      ]);
      pageToken = switch (body) {
        {'nextPageToken': final String next} => next,
        _ => null,
      };
    } while (pageToken != null);
    return files;
  }

  /// Uploads [file] as `ledgerly.sqlite` in `appDataFolder` with two plain
  /// requests: a resumable-session `POST` with the metadata, then one `PUT`
  /// of the bytes to the session's `Location`. `fields` is a `files.create`
  /// parameter, so it goes on the `POST`; the `PUT` returns the files
  /// resource. When that resource has no `size`, a `files.get` reads it.
  Future<({String id, int size})> upload(
    String token,
    File file,
    Map<String, String> appProperties,
  ) async {
    final length = await file.length();
    final session = await _dio.post<Object?>(
      _upload,
      queryParameters: {'uploadType': 'resumable', 'fields': 'id,size'},
      data: {
        'name': 'ledgerly.sqlite',
        'parents': ['appDataFolder'],
        'appProperties': appProperties,
      },
      options: _auth(token, {
        'X-Upload-Content-Type': 'application/vnd.sqlite3',
        'X-Upload-Content-Length': length,
      }),
    );
    final created = await _dio.put<Object?>(
      session.headers.value('location')!,
      data: file.openRead(),
      // The shared client bounds no send, so a stalled network would hold
      // the backup for the kernel's retransmission timeout. This allows
      // any uplink faster than 16 KiB/s. Its 10 s receive bound also times
      // the wait for Drive's response after the last byte; a timeout there
      // can drop a file Drive has stored, which later reads as a clone.
      options: _auth(token, {'Content-Length': length}).copyWith(
        sendTimeout: Duration(seconds: 60 + length ~/ 16384),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    switch (created.data) {
      case {'id': final String id, 'size': final String size}:
        return (id: id, size: int.parse(size));
      case {'id': final String id}:
        final metadata = await _dio.get<Object?>(
          '$_files/$id',
          queryParameters: {'fields': 'size'},
          options: _auth(token),
        );
        if (metadata.data case {'size': final String size}) {
          return (id: id, size: int.parse(size));
        }
    }
    throw const FormatException('Drive returned no file id and size');
  }

  /// Saves file [id]'s content to [path]; dio deletes the partial file
  /// when the download fails.
  Future<void> download(String token, String id, String path) => _dio.download(
    '$_files/$id',
    path,
    queryParameters: {'alt': 'media'},
    deleteOnError: true,
    options: _auth(token),
  );

  /// Deletes file [id]. A 404 counts as deleted: the file is already gone.
  Future<void> delete(String token, String id) => _dio.delete<Object?>(
    '$_files/$id',
    options: _auth(token).copyWith(
      validateStatus: (status) =>
          status == 404 || (status != null && status ~/ 100 == 2),
    ),
  );
}
