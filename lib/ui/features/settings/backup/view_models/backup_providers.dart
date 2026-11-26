// Read-only providers for the Google Drive backup screen and the Settings
// tile (docs/superpowers/specs/2026-11-23-cloud-backup-design.md).

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../../app/providers/repository_providers.dart';
import '../../../../../domain/models/drive_backup.dart';

part 'backup_providers.g.dart';

/// The connected account and its backups, or null when this device is not
/// connected. Fails with a [BackupException]; `notAuthorized` means the
/// screen offers Reconnect (D-19). Every controller command invalidates it.
@Riverpod(dependencies: [backupRepository])
Future<BackupAccount?> backupAccount(Ref ref) =>
    ref.watch(backupRepositoryProvider).account();

@Riverpod(dependencies: [userPreferencesRepository])
Stream<BackupFrequency> backupFrequency(Ref ref) =>
    ref.watch(userPreferencesRepositoryProvider).watchBackupFrequency();

@Riverpod(dependencies: [userPreferencesRepository])
Stream<DateTime?> backupLastBackupAt(Ref ref) =>
    ref.watch(userPreferencesRepositoryProvider).watchLastBackupAt();
