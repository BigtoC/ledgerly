import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// One release asset. `digest` is GitHub's `sha256:<hex>` string and
/// `size` its byte count; either is null when the API omits it.
typedef ReleaseAsset = ({String name, String url, String? digest, int? size});

/// A published release: its git tag and downloadable assets.
typedef LatestRelease = ({String tagName, List<ReleaseAsset> assets});

/// Reads the latest published Ledgerly release from the GitHub API.
///
/// A fixed GET with no query parameters and no user data. Returns raw
/// parsed data as records: the `services_forbid_upstream_and_siblings`
/// import rule forbids this layer from importing models or repositories.
/// The download is a GET of a release asset URL with no user data, saved
/// under [updatesDirectory].
///
/// Throws [DioException] on network or HTTP errors. A failed release lookup
/// propagates through `AppUpdateRepository.findUpdate` to
/// `AvailableAppUpdate.checkAfter`, which logs only the exception type; a
/// failed download is wrapped by the repository.
class AppReleaseService {
  AppReleaseService(
    this._dio, {
    Future<Directory> Function()? temporaryDirectory,
  }) : _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory;

  final Dio _dio;
  final Future<Directory> Function() _temporaryDirectory;

  static const String _latestReleaseUrl =
      'https://api.github.com/repos/BigtoC/ledgerly/releases/latest';

  /// The latest release's tag and assets, or null when the body does not
  /// have the expected shape. Asset entries without a string `name` and
  /// `browser_download_url` are skipped.
  Future<LatestRelease?> fetchLatestRelease() async {
    final response = await _dio.get<Object?>(
      _latestReleaseUrl,
      options: Options(
        headers: const {'Accept': 'application/vnd.github+json'},
      ),
    );
    if (response.data case {
      'tag_name': final String tagName,
      'assets': final List<dynamic> assets,
    }) {
      return (
        tagName: tagName,
        assets: [
          for (final asset in assets)
            if (asset case {
              'name': final String name,
              'browser_download_url': final String url,
            })
              (
                name: name,
                url: url,
                digest: switch (asset['digest']) {
                  final String d => d,
                  _ => null,
                },
                size: switch (asset['size']) {
                  final int s => s,
                  _ => null,
                },
              ),
        ],
      );
    }
    return null;
  }

  /// Downloads [url] to [path], following redirects. dio deletes the
  /// partial file when the download fails. Throws [DioException] on
  /// network or HTTP errors.
  Future<void> download(
    Uri url,
    String path, {
    void Function(int received, int total)? onProgress,
  }) => _dio.downloadUri(
    url,
    path,
    onReceiveProgress: onProgress,
    deleteOnError: true,
  );

  /// `<cache>/updates`, where downloaded update APKs are kept. Created,
  /// with any missing parents, when it does not exist yet.
  Future<Directory> updatesDirectory() async =>
      Directory('${(await _temporaryDirectory()).path}/updates')
          .create(recursive: true);
}
