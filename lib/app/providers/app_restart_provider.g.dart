// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_restart_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Rebuilds the app on a fresh database and container. Overridden by
/// bootstrapFor; only a restore calls it.

@ProviderFor(appRestart)
final appRestartProvider = AppRestartProvider._();

/// Rebuilds the app on a fresh database and container. Overridden by
/// bootstrapFor; only a restore calls it.

final class AppRestartProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// Rebuilds the app on a fresh database and container. Overridden by
  /// bootstrapFor; only a restore calls it.
  AppRestartProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRestartProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$appRestartHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return appRestart(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$appRestartHash() => r'f3b73556802080dc1adf129f623c85dd42d8bbee';
