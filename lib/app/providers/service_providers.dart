import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/services/csv_file_service.dart';
import '../../data/services/exchange_rate_service.dart';
import '../../data/services/google_auth_service.dart';
import '../../data/services/package_info_service.dart';

part 'service_providers.g.dart';

// Service providers. Only `lib/app/providers/` imports this file, to
// build repositories, use cases and app-level values. The layer rules in
// `import_analysis_options.yaml` forbid it everywhere under
// `lib/ui/`, so features reach a service only through one of those.

/// Shared HTTP client for every HTTP service. Conservative timeouts; the
/// client is closed when the owning container is disposed.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
}

/// Exchange-rate HTTP service. Uses the shared [dioProvider] client.
@Riverpod(keepAlive: true, dependencies: [])
ExchangeRateService exchangeRateService(Ref ref) =>
    ExchangeRateService(ref.watch(dioProvider));

/// System file picker for CSV import. Tests override it with a fake that
/// returns fixture bytes.
@Riverpod(keepAlive: true, dependencies: [])
CsvFileService csvFileService(Ref ref) => CsvFileService();

/// Installed app version, read from the platform.
@Riverpod(keepAlive: true)
PackageInfoService packageInfoService(Ref ref) => const PackageInfoService();

/// Google sign-in for Drive backup, over the process-wide
/// [GoogleSignIn.instance]. A provider of its own because only this file
/// in `lib/app/` may import `google_sign_in`.
@Riverpod(keepAlive: true)
GoogleAuthService googleAuthService(Ref ref) =>
    GoogleAuthService(GoogleSignIn.instance);
