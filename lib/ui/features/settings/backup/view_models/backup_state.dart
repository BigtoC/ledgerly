// Google Drive backup screen state
// (docs/superpowers/specs/2026-11-23-cloud-backup-design.md, D-18).
//
// No `done` state: the refreshed "Last backup" line confirms success, and
// the keep-alive controller would show `done` on every later visit.

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../../domain/models/drive_backup.dart';

part 'backup_state.freezed.dart';

enum BackupJob { connect, disconnect, backup, restore, delete }

@freezed
sealed class BackupState with _$BackupState {
  const factory BackupState.idle() = BackupIdle;
  const factory BackupState.working(BackupJob job) = BackupWorking;

  /// The last command failed. Stays until the next command starts.
  const factory BackupState.failed(BackupFailure failure) = BackupFailed;
}
