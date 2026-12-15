// Google Drive backup controller
// (docs/superpowers/specs/2026-11-23-cloud-backup-design.md).
//
// Keep-alive (not a family, so allowed) so an upload keeps going when the
// user leaves the Backup screen. build() has no side effects. The working
// guard in [BackupController._run] is the single owner of "already
// requested": the first frame, onShow and every tap go through it. Logs
// only the exception type, never an email, a path or backup data.

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../../app/providers/app_restart_provider.dart';
import '../../../../../app/providers/repository_providers.dart';
import '../../../../../data/repositories/backup_repository.dart';
import '../../../../../domain/models/drive_backup.dart';
import 'backup_providers.dart';
import 'backup_state.dart';

part 'backup_controller.g.dart';

@Riverpod(
  keepAlive: true,
  dependencies: [
    backupRepository,
    userPreferencesRepository,
    backupAccount,
    appRestart,
  ],
)
class BackupController extends _$BackupController {
  @override
  BackupState build() => const BackupState.idle();

  /// The restore offer (D-25), or null on cancel, failure, an ignored
  /// command, or nothing to offer.
  Future<DriveBackup?> connect() =>
      _run<DriveBackup?>(BackupJob.connect, (repo) => repo.connect());

  Future<void> disconnect() =>
      _run(BackupJob.disconnect, (repo) => repo.disconnect());

  Future<void> backUpNow() => _run(BackupJob.backup, (repo) => repo.backUp());

  Future<void> delete(DriveBackup b) =>
      _run(BackupJob.delete, (repo) => repo.delete(b));

  /// Stages [b], then restarts the app on it. The restart disposes this
  /// controller's container, so it is read before the first await.
  Future<void> restore(DriveBackup b) {
    final restart = ref.read(appRestartProvider);
    return _run(BackupJob.restore, (repo) async {
      await repo.stageRestore(b);
      await restart();
    });
  }

  /// Returns without writing while the state is [BackupWorking] (the radio
  /// is disabled then; this is the programmatic guard). A throw sets
  /// failed(unknown) only when the state is not [BackupWorking], so a
  /// running job keeps its state and its guard.
  Future<void> setFrequency(BackupFrequency f) async {
    if (state is BackupWorking) return;
    try {
      await ref.read(userPreferencesRepositoryProvider).setBackupFrequency(f);
    } catch (e) {
      debugPrint('[BackupController] setFrequency failed: ${e.runtimeType}');
      if (ref.mounted && state is! BackupWorking) {
        state = const BackupState.failed(BackupFailure.unknown);
      }
    }
  }

  /// The automatic backup: runs one when it is due, after [after] (the
  /// startup FX refresh) or 30 s. When not connected, off or not due it
  /// returns before waiting, so it starts no timer. It checks again after
  /// the wait, because a tap, another trigger's backup, Disconnect or Off
  /// may have finished during it. Never throws, because the callers do not
  /// await it.
  Future<void> backUpIfDue({required Future<void> after}) async {
    if (state is BackupWorking || !await _isDue()) return;
    await after.timeout(const Duration(seconds: 30), onTimeout: () {});
    if (await _isDue()) await backUpNow();
  }

  /// False when the container is disposed or the check throws.
  Future<bool> _isDue() async {
    if (!ref.mounted) return false;
    try {
      return await ref.read(backupRepositoryProvider).isDue() && ref.mounted;
    } on Object catch (e) {
      debugPrint('[BackupController] isDue failed: ${e.runtimeType}');
      return false;
    }
  }

  /// Ignores a command while one is working. Maps BackupException to its
  /// failure and anything else to unknown (logging only the runtimeType),
  /// then returns at once if !ref.mounted, writing neither the state nor
  /// ref.invalidate(backupAccountProvider) (both throw UnmountedRefException
  /// on a disposed ref). Otherwise it writes the state and invalidates
  /// backupAccountProvider so the screen re-reads Drive. Returns the body's
  /// result on success, and null when the command is ignored or fails.
  Future<T?> _run<T>(
    BackupJob job,
    Future<T> Function(BackupRepository repo) body,
  ) async {
    if (state is BackupWorking) return null;
    final repo = ref.read(backupRepositoryProvider);
    state = BackupState.working(job);
    T? result;
    BackupState next = const BackupState.idle();
    try {
      result = await body(repo);
    } on BackupException catch (e) {
      next = BackupState.failed(e.failure);
    } catch (e) {
      debugPrint('[BackupController] ${job.name} failed: ${e.runtimeType}');
      next = const BackupState.failed(BackupFailure.unknown);
    }
    if (!ref.mounted) return result;
    state = next;
    ref.invalidate(backupAccountProvider);
    return result;
  }
}
