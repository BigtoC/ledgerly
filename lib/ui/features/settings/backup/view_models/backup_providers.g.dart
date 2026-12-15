// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The connected account and its backups, or null when this device is not
/// connected. Fails with a [BackupException]; `notAuthorized` means the
/// screen offers Reconnect (D-19). Every controller command invalidates it.

@ProviderFor(backupAccount)
final backupAccountProvider = BackupAccountProvider._();

/// The connected account and its backups, or null when this device is not
/// connected. Fails with a [BackupException]; `notAuthorized` means the
/// screen offers Reconnect (D-19). Every controller command invalidates it.

final class BackupAccountProvider
    extends
        $FunctionalProvider<
          AsyncValue<BackupAccount?>,
          BackupAccount?,
          FutureOr<BackupAccount?>
        >
    with $FutureModifier<BackupAccount?>, $FutureProvider<BackupAccount?> {
  /// The connected account and its backups, or null when this device is not
  /// connected. Fails with a [BackupException]; `notAuthorized` means the
  /// screen offers Reconnect (D-19). Every controller command invalidates it.
  BackupAccountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupAccountProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[backupRepositoryProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          BackupAccountProvider.$allTransitiveDependencies0,
          BackupAccountProvider.$allTransitiveDependencies1,
          BackupAccountProvider.$allTransitiveDependencies2,
        ],
      );

  static final $allTransitiveDependencies0 = backupRepositoryProvider;
  static final $allTransitiveDependencies1 =
      BackupRepositoryProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 =
      BackupRepositoryProvider.$allTransitiveDependencies1;

  @override
  String debugGetCreateSourceHash() => _$backupAccountHash();

  @$internal
  @override
  $FutureProviderElement<BackupAccount?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BackupAccount?> create(Ref ref) {
    return backupAccount(ref);
  }
}

String _$backupAccountHash() => r'31ea0dd33b463243ec1b1593254373c89ed51e9d';

@ProviderFor(backupFrequency)
final backupFrequencyProvider = BackupFrequencyProvider._();

final class BackupFrequencyProvider
    extends
        $FunctionalProvider<
          AsyncValue<BackupFrequency>,
          BackupFrequency,
          Stream<BackupFrequency>
        >
    with $FutureModifier<BackupFrequency>, $StreamProvider<BackupFrequency> {
  BackupFrequencyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupFrequencyProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[userPreferencesRepositoryProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          BackupFrequencyProvider.$allTransitiveDependencies0,
          BackupFrequencyProvider.$allTransitiveDependencies1,
        ],
      );

  static final $allTransitiveDependencies0 = userPreferencesRepositoryProvider;
  static final $allTransitiveDependencies1 =
      UserPreferencesRepositoryProvider.$allTransitiveDependencies0;

  @override
  String debugGetCreateSourceHash() => _$backupFrequencyHash();

  @$internal
  @override
  $StreamProviderElement<BackupFrequency> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<BackupFrequency> create(Ref ref) {
    return backupFrequency(ref);
  }
}

String _$backupFrequencyHash() => r'8a2ee47eedd6d8ec4aacebfcf05edfa78af5a22d';

@ProviderFor(backupLastBackupAt)
final backupLastBackupAtProvider = BackupLastBackupAtProvider._();

final class BackupLastBackupAtProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime?>, DateTime?, Stream<DateTime?>>
    with $FutureModifier<DateTime?>, $StreamProvider<DateTime?> {
  BackupLastBackupAtProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupLastBackupAtProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[userPreferencesRepositoryProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          BackupLastBackupAtProvider.$allTransitiveDependencies0,
          BackupLastBackupAtProvider.$allTransitiveDependencies1,
        ],
      );

  static final $allTransitiveDependencies0 = userPreferencesRepositoryProvider;
  static final $allTransitiveDependencies1 =
      UserPreferencesRepositoryProvider.$allTransitiveDependencies0;

  @override
  String debugGetCreateSourceHash() => _$backupLastBackupAtHash();

  @$internal
  @override
  $StreamProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime?> create(Ref ref) {
    return backupLastBackupAt(ref);
  }
}

String _$backupLastBackupAtHash() =>
    r'd8d1cfe8f1168240f75d338a0bf349b170a25dbd';
