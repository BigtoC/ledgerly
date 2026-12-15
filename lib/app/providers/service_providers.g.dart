// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Shared HTTP client for every HTTP service. Conservative timeouts; the
/// client is closed when the owning container is disposed.

@ProviderFor(dio)
final dioProvider = DioProvider._();

/// Shared HTTP client for every HTTP service. Conservative timeouts; the
/// client is closed when the owning container is disposed.

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// Shared HTTP client for every HTTP service. Conservative timeouts; the
  /// client is closed when the owning container is disposed.
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'609f409fd9322951631485f1281f0561805462f7';

/// Exchange-rate HTTP service. Uses the shared [dioProvider] client.

@ProviderFor(exchangeRateService)
final exchangeRateServiceProvider = ExchangeRateServiceProvider._();

/// Exchange-rate HTTP service. Uses the shared [dioProvider] client.

final class ExchangeRateServiceProvider
    extends
        $FunctionalProvider<
          ExchangeRateService,
          ExchangeRateService,
          ExchangeRateService
        >
    with $Provider<ExchangeRateService> {
  /// Exchange-rate HTTP service. Uses the shared [dioProvider] client.
  ExchangeRateServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exchangeRateServiceProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$exchangeRateServiceHash();

  @$internal
  @override
  $ProviderElement<ExchangeRateService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExchangeRateService create(Ref ref) {
    return exchangeRateService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExchangeRateService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExchangeRateService>(value),
    );
  }
}

String _$exchangeRateServiceHash() =>
    r'54cac23382bca3bc90ff6bca49f4643fc47a093d';

/// System file picker for CSV import. Tests override it with a fake that
/// returns fixture bytes.

@ProviderFor(csvFileService)
final csvFileServiceProvider = CsvFileServiceProvider._();

/// System file picker for CSV import. Tests override it with a fake that
/// returns fixture bytes.

final class CsvFileServiceProvider
    extends $FunctionalProvider<CsvFileService, CsvFileService, CsvFileService>
    with $Provider<CsvFileService> {
  /// System file picker for CSV import. Tests override it with a fake that
  /// returns fixture bytes.
  CsvFileServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'csvFileServiceProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$csvFileServiceHash();

  @$internal
  @override
  $ProviderElement<CsvFileService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CsvFileService create(Ref ref) {
    return csvFileService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CsvFileService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CsvFileService>(value),
    );
  }
}

String _$csvFileServiceHash() => r'55d5f03b94b6deba083b3656e22a9bc1598b0cb1';

/// Installed app version, read from the platform.

@ProviderFor(packageInfoService)
final packageInfoServiceProvider = PackageInfoServiceProvider._();

/// Installed app version, read from the platform.

final class PackageInfoServiceProvider
    extends
        $FunctionalProvider<
          PackageInfoService,
          PackageInfoService,
          PackageInfoService
        >
    with $Provider<PackageInfoService> {
  /// Installed app version, read from the platform.
  PackageInfoServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'packageInfoServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$packageInfoServiceHash();

  @$internal
  @override
  $ProviderElement<PackageInfoService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PackageInfoService create(Ref ref) {
    return packageInfoService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PackageInfoService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PackageInfoService>(value),
    );
  }
}

String _$packageInfoServiceHash() =>
    r'a1fa9d164b92ae9a9e54e503b578a34f81ce8b61';

/// Google sign-in for Drive backup, over the process-wide
/// [GoogleSignIn.instance]. A provider of its own because only this file
/// in `lib/app/` may import `google_sign_in`.

@ProviderFor(googleAuthService)
final googleAuthServiceProvider = GoogleAuthServiceProvider._();

/// Google sign-in for Drive backup, over the process-wide
/// [GoogleSignIn.instance]. A provider of its own because only this file
/// in `lib/app/` may import `google_sign_in`.

final class GoogleAuthServiceProvider
    extends
        $FunctionalProvider<
          GoogleAuthService,
          GoogleAuthService,
          GoogleAuthService
        >
    with $Provider<GoogleAuthService> {
  /// Google sign-in for Drive backup, over the process-wide
  /// [GoogleSignIn.instance]. A provider of its own because only this file
  /// in `lib/app/` may import `google_sign_in`.
  GoogleAuthServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'googleAuthServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$googleAuthServiceHash();

  @$internal
  @override
  $ProviderElement<GoogleAuthService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GoogleAuthService create(Ref ref) {
    return googleAuthService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoogleAuthService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoogleAuthService>(value),
    );
  }
}

String _$googleAuthServiceHash() => r'a65a44933d93bd39090d886555b97c951a69f579';
