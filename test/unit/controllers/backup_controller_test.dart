// Guards BackupController (docs/superpowers/specs/2026-11-23-cloud-backup-design.md):
// each command's idle → working(job) → idle / failed(failure) path and the
// account re-read, the working guard, the restore offer from connect, the
// automatic backUpIfDue (due check, the wait for the startup refresh and
// its 30 s cap, the due check again after it, no timer when nothing is
// due, nothing once the container is disposed), restore's restart, and
// setFrequency's guard. Also the slice's read-only providers.

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/bootstrap.dart';
import 'package:ledgerly/app/providers/app_restart_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/data/repositories/backup_repository.dart';
import 'package:ledgerly/data/repositories/user_preferences_repository.dart';
import 'package:ledgerly/domain/models/drive_backup.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_controller.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_providers.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_state.dart';

class _MockBackupRepository extends Mock implements BackupRepository {}

class _MockUserPreferencesRepository extends Mock
    implements UserPreferencesRepository {}

final DriveBackup _backup = (
  id: 'file-1',
  deviceId: 'device-2',
  createdAt: DateTime.utc(2026, 11, 23, 14, 5),
  platform: 'android',
  appVersion: '0.10.4',
  sizeBytes: 1258291,
  isThisDevice: false,
  restorable: true,
);

const _idle = BackupState.idle();

@Dependencies([
  BackupController,
  backupAccount,
  backupFrequency,
  backupLastBackupAt,
])
void main() {
  late _MockBackupRepository repo;
  late _MockUserPreferencesRepository prefs;
  late ProviderContainer container;
  late List<BackupState> states;
  // The order of stageRestore and the restart.
  late List<String> calls;
  late Future<void> Function() restart;

  setUpAll(() {
    registerFallbackValue(_backup);
    registerFallbackValue(BackupFrequency.off);
  });

  setUp(() {
    repo = _MockBackupRepository();
    prefs = _MockUserPreferencesRepository();
    calls = [];
    restart = () async => calls.add('restart');
    when(() => repo.account()).thenAnswer((_) async => null);
    container = ProviderContainer(
      retry: noProviderRetry,
      overrides: [
        backupRepositoryProvider.overrideWithValue(repo),
        userPreferencesRepositoryProvider.overrideWithValue(prefs),
        appRestartProvider.overrideWithValue(() => restart()),
      ],
    );
    addTearDown(container.dispose);
    states = [];
    container.listen(
      backupControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );
    // The screen's subscription: an invalidate makes it list again.
    container.listen(backupAccountProvider, (_, _) {});
  });

  @Dependencies([BackupController])
  BackupController controller() =>
      container.read(backupControllerProvider.notifier);

  /// Stubs the repository call behind [job] with [answer].
  void stubJob(BackupJob job, Future<void> Function() answer) {
    switch (job) {
      case BackupJob.connect:
        when(() => repo.connect()).thenAnswer((_) async {
          await answer();
          return null;
        });
      case BackupJob.disconnect:
        when(() => repo.disconnect()).thenAnswer((_) => answer());
      case BackupJob.backup:
        when(() => repo.backUp()).thenAnswer((_) => answer());
      case BackupJob.restore:
        when(() => repo.stageRestore(any())).thenAnswer((_) => answer());
      case BackupJob.delete:
        when(() => repo.delete(any())).thenAnswer((_) => answer());
    }
  }

  @Dependencies([BackupController])
  Future<void> run(BackupJob job) => switch (job) {
    BackupJob.connect => controller().connect(),
    BackupJob.disconnect => controller().disconnect(),
    BackupJob.backup => controller().backUpNow(),
    BackupJob.restore => controller().restore(_backup),
    BackupJob.delete => controller().delete(_backup),
  };

  test('build is idle', () {
    expect(states, [_idle]);
  });

  for (final job in BackupJob.values) {
    group(job.name, () {
      test('goes idle → working → idle and lists the account again', () async {
        stubJob(job, () async {});
        await pumpEventQueue();
        clearInteractions(repo);

        await run(job);
        await pumpEventQueue();

        expect(states, [_idle, BackupState.working(job), _idle]);
        verify(() => repo.account()).called(1);
      });

      test('a BackupException fails with its failure, anything else with '
          'unknown, and each lists the account again', () async {
        await pumpEventQueue();
        clearInteractions(repo);

        for (final failure in BackupFailure.values) {
          stubJob(job, () async => throw BackupException(failure));
          await run(job);
          await pumpEventQueue();
          expect(states.last, BackupState.failed(failure));
        }
        stubJob(job, () async => throw StateError('boom'));
        await run(job);
        await pumpEventQueue();

        expect(states.last, const BackupState.failed(BackupFailure.unknown));
        verify(() => repo.account()).called(BackupFailure.values.length + 1);
      });
    });
  }

  test('a command while one is working is ignored', () async {
    final upload = Completer<void>();
    stubJob(BackupJob.backup, () => upload.future);
    final backup = controller().backUpNow();

    for (final job in BackupJob.values) {
      await run(job);
    }
    await controller().backUpIfDue(after: Future.value());

    expect(states, [_idle, const BackupState.working(BackupJob.backup)]);
    verify(() => repo.backUp()).called(1);
    verifyNever(() => repo.connect());
    verifyNever(() => repo.disconnect());
    verifyNever(() => repo.stageRestore(any()));
    verifyNever(() => repo.delete(any()));
    verifyNever(() => repo.isDue());
    expect(calls, isEmpty);
    upload.complete();
    await backup;
  });

  group('connect', () {
    test("returns the repository's restore offer", () async {
      when(() => repo.connect()).thenAnswer((_) async => _backup);

      expect(await controller().connect(), _backup);
    });

    test('returns null when there is nothing to offer', () async {
      when(() => repo.connect()).thenAnswer((_) async => null);

      expect(await controller().connect(), isNull);
      expect(states.last, _idle);
    });

    test('returns null when it fails', () async {
      when(() => repo.connect())
          .thenThrow(const BackupException(BackupFailure.noNetwork));

      expect(await controller().connect(), isNull);
      expect(states.last, const BackupState.failed(BackupFailure.noNetwork));
    });

    test('returns null when it is ignored', () async {
      final upload = Completer<void>();
      stubJob(BackupJob.backup, () => upload.future);
      when(() => repo.connect()).thenAnswer((_) async => _backup);
      final backup = controller().backUpNow();

      expect(await controller().connect(), isNull);
      upload.complete();
      await backup;
    });
  });

  group('backUpIfDue', () {
    test('does nothing and starts no timer when no backup is due', () {
      fakeAsync((async) {
        when(() => repo.isDue()).thenAnswer((_) async => false);

        unawaited(controller().backUpIfDue(after: Completer<void>().future));
        async.flushMicrotasks();

        expect(async.pendingTimers, isEmpty);
        verifyNever(() => repo.backUp());
        expect(states, [_idle]);
      });
    });

    test('does nothing and starts no timer when the due check throws', () {
      fakeAsync((async) {
        // isDue is async, so a failure arrives as an errored future.
        when(() => repo.isDue())
            .thenAnswer((_) async => throw StateError('bad row'));

        unawaited(controller().backUpIfDue(after: Completer<void>().future));
        async.flushMicrotasks();

        expect(async.pendingTimers, isEmpty);
        verifyNever(() => repo.backUp());
        expect(states, [_idle]);
      });
    });

    test('waits for after, then backs up once', () async {
      when(() => repo.isDue()).thenAnswer((_) async => true);
      stubJob(BackupJob.backup, () async {});
      final after = Completer<void>();

      final done = controller().backUpIfDue(after: after.future);
      await pumpEventQueue();
      verifyNever(() => repo.backUp());
      after.complete();
      await done;

      verify(() => repo.backUp()).called(1);
      expect(states, [
        _idle,
        const BackupState.working(BackupJob.backup),
        _idle,
      ]);
    });

    test('stops waiting for after after 30 s', () {
      fakeAsync((async) {
        when(() => repo.isDue()).thenAnswer((_) async => true);
        stubJob(BackupJob.backup, () async {});

        unawaited(controller().backUpIfDue(after: Completer<void>().future));
        async.elapse(const Duration(seconds: 29));
        verifyNever(() => repo.backUp());
        async.elapse(const Duration(seconds: 1));

        verify(() => repo.backUp()).called(1);
      });
    });

    test('a first-frame call and an onShow call that overlap run one '
        'backup', () async {
      when(() => repo.isDue()).thenAnswer((_) async => true);
      final upload = Completer<void>();
      stubJob(BackupJob.backup, () => upload.future);

      final firstFrame = controller().backUpIfDue(after: Future.value());
      final onShow = controller().backUpIfDue(after: Future.value());
      await pumpEventQueue();
      upload.complete();
      await Future.wait([firstFrame, onShow]);

      // Both passed both due checks; _run's working re-check stopped one.
      verify(() => repo.isDue()).called(4);
      verify(() => repo.backUp()).called(1);
    });

    test('a backup that finishes while it waits (a tap) runs no second '
        'one', () async {
      var due = true;
      when(() => repo.isDue()).thenAnswer((_) async => due);
      stubJob(BackupJob.backup, () async => due = false);
      final after = Completer<void>();

      final automatic = controller().backUpIfDue(after: after.future);
      await pumpEventQueue();
      await controller().backUpNow();
      after.complete();
      await automatic;

      verify(() => repo.backUp()).called(1);
    });

    test('starts no timer when the container is disposed during the due '
        'check', () {
      fakeAsync((async) {
        final due = Completer<bool>();
        when(() => repo.isDue()).thenAnswer((_) => due.future);

        unawaited(controller().backUpIfDue(after: Completer<void>().future));
        async.flushMicrotasks();
        container.dispose();
        due.complete(true);
        async.flushMicrotasks();

        expect(async.pendingTimers, isEmpty);
      });
    });

    test('a container disposed while it waits (a restore restart) backs '
        'nothing up and does not throw', () {
      fakeAsync((async) {
        when(() => repo.isDue()).thenAnswer((_) async => true);
        stubJob(BackupJob.backup, () async {});

        unawaited(controller().backUpIfDue(after: Completer<void>().future));
        async.flushMicrotasks();
        container.dispose();
        async.elapse(const Duration(seconds: 30));

        verifyNever(() => repo.backUp());
      });
    });
  });

  group('restore', () {
    test('stages the backup, then restarts the app', () async {
      when(() => repo.stageRestore(_backup))
          .thenAnswer((_) async => calls.add('stage'));

      await controller().restore(_backup);

      expect(calls, ['stage', 'restart']);
    });

    test('a staging failure fails and does not restart', () async {
      when(() => repo.stageRestore(any()))
          .thenThrow(const BackupException(BackupFailure.corrupt));

      await controller().restore(_backup);

      expect(states.last, const BackupState.failed(BackupFailure.corrupt));
      expect(calls, isEmpty);
    });

    test('a restart that disposes the container completes without '
        'throwing', () async {
      stubJob(BackupJob.restore, () async {});
      restart = () async => container.dispose();

      await expectLater(controller().restore(_backup), completes);
      expect(states, [_idle, const BackupState.working(BackupJob.restore)]);
    });
  });

  group('setFrequency', () {
    test('writes the preference', () async {
      when(() => prefs.setBackupFrequency(any())).thenAnswer((_) async {});

      await controller().setFrequency(BackupFrequency.daily);

      verify(() => prefs.setBackupFrequency(BackupFrequency.daily)).called(1);
      expect(states, [_idle]);
    });

    test('a failed write fails with unknown', () async {
      when(() => prefs.setBackupFrequency(any()))
          .thenAnswer((_) async => throw StateError('db closed'));

      await controller().setFrequency(BackupFrequency.weekly);

      expect(states.last, const BackupState.failed(BackupFailure.unknown));
    });

    test('a write that fails during working(backup) leaves the state '
        'alone', () async {
      final write = Completer<void>();
      when(() => prefs.setBackupFrequency(any()))
          .thenAnswer((_) => write.future);
      final upload = Completer<void>();
      stubJob(BackupJob.backup, () => upload.future);

      final setting = controller().setFrequency(BackupFrequency.daily);
      final backup = controller().backUpNow();
      write.completeError(StateError('db closed'));
      await setting;

      expect(states.last, const BackupState.working(BackupJob.backup));
      upload.complete();
      await backup;
    });

    test('a write that fails after the container is disposed (a restore '
        'restart) completes without throwing', () async {
      final write = Completer<void>();
      when(() => prefs.setBackupFrequency(any()))
          .thenAnswer((_) => write.future);

      final setting = controller().setFrequency(BackupFrequency.daily);
      container.dispose();
      write.completeError(StateError('db closed'));

      await expectLater(setting, completes);
    });

    test('a call during working(disconnect) writes nothing', () async {
      final disconnecting = Completer<void>();
      stubJob(BackupJob.disconnect, () => disconnecting.future);
      final disconnect = controller().disconnect();

      await controller().setFrequency(BackupFrequency.daily);

      verifyNever(() => prefs.setBackupFrequency(any()));
      disconnecting.complete();
      await disconnect;
    });
  });

  test('the providers read the account and the backup preferences', () async {
    final at = DateTime.utc(2026, 11, 23, 14, 5);
    final BackupAccount account = (email: 'a@example.com', backups: [_backup]);
    when(() => repo.account()).thenAnswer((_) async => account);
    when(() => prefs.watchBackupFrequency())
        .thenAnswer((_) => Stream.value(BackupFrequency.weekly));
    when(() => prefs.watchLastBackupAt()).thenAnswer((_) => Stream.value(at));
    container
      ..invalidate(backupAccountProvider)
      ..listen(backupFrequencyProvider, (_, _) {})
      ..listen(backupLastBackupAtProvider, (_, _) {});

    expect(await container.read(backupAccountProvider.future), account);
    expect(
      await container.read(backupFrequencyProvider.future),
      BackupFrequency.weekly,
    );
    expect(await container.read(backupLastBackupAtProvider.future), at);
  });
}
