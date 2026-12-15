// BackupScreen widget tests
// (docs/superpowers/specs/2026-11-23-cloud-backup-design.md), with a fake
// controller whose `build()` returns a fixed state and whose commands only
// record calls, and overridden account and frequency providers.
//
// Covers account loading, the load failure (Retry, its message slot and
// Disconnect), the not-connected and reconnect bodies, the restore offer
// after Connect and Reconnect (also while the body changes behind it), the
// connected body (email, radio, Back up now, the message slot, the list and
// the last-backup line), every action disabled while a job works, the pop
// block while restoring, the Restore, Delete and Disconnect confirms (and
// a backup that starts while one is open), 2x text scale at 390 wide and in
// the 560-wide dialog, and one zh_TW render.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/bootstrap.dart';
import 'package:ledgerly/core/l10n/app_localizations_delegates.dart';
import 'package:ledgerly/core/utils/date_helpers.dart';
import 'package:ledgerly/domain/models/drive_backup.dart';
import 'package:ledgerly/l10n/app_localizations.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_controller.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_providers.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_state.dart';
import 'package:ledgerly/ui/features/settings/backup/views/backup_screen.dart';

import '../../../support/text_scale.dart';

class _FakeBackupController(
  final BackupState _fixed,
  final List<Object> _calls,
  final Future<DriveBackup?> Function(Ref ref) _onConnect,
) extends BackupController {
  @override
  BackupState build() => _fixed;

  @override
  Future<DriveBackup?> connect() {
    _calls.add('connect');
    return _onConnect(ref);
  }

  @override
  Future<void> disconnect() async => _calls.add('disconnect');

  @override
  Future<void> backUpNow() async => _calls.add('backUpNow');

  @override
  Future<void> delete(DriveBackup b) async => _calls.add(('delete', b.id));

  @override
  Future<void> restore(DriveBackup b) async => _calls.add(('restore', b.id));

  @override
  Future<void> setFrequency(BackupFrequency f) async => _calls.add(f);

  /// An automatic backup starting, as onShow can start one.
  void startBackup() => state = const BackupState.working(BackupJob.backup);
}

final _en = lookupAppLocalizations(const Locale('en'));

const _email = 'me@example.com';

final DriveBackup _other = (
  id: 'other',
  deviceId: 'device-2',
  createdAt: DateTime.utc(2026, 11, 24, 9, 30),
  platform: 'ios',
  appVersion: '0.10.5',
  sizeBytes: 2516582, // 2.4 MB
  isThisDevice: false,
  restorable: true,
);

final DriveBackup _mine = (
  id: 'mine',
  deviceId: 'device-1',
  createdAt: DateTime.utc(2026, 11, 23, 14, 5),
  platform: 'android',
  appVersion: '0.10.4',
  sizeBytes: 1258291, // 1.2 MB
  isThisDevice: true,
  restorable: true,
);

final DriveBackup _tooNew = (
  id: 'too-new',
  deviceId: 'device-3',
  createdAt: DateTime.utc(2026, 11, 22, 8),
  platform: 'android',
  appVersion: '0.11.0',
  sizeBytes: 524288, // 0.5 MB
  isThisDevice: false,
  restorable: false,
);

final BackupAccount _connected = (
  email: _email,
  backups: [_other, _mine, _tooNew],
);

const _notAuthorized = BackupException(BackupFailure.notAuthorized);

const _connectButton = ValueKey('backupConnectButton');
const _accountTile = ValueKey('backupAccountTile');
const _backUpNow = ValueKey('backupNowButton');
const _reconnectButton = ValueKey('backupReconnectButton');

ValueKey<String> _entry(String id) => ValueKey('backupEntry:$id');
ValueKey<String> _menu(String id) => ValueKey('backupEntry:$id:menu');

String _date(DriveBackup b, [String locale = 'en']) =>
    DateHelpers.formatDisplayDateTime(b.createdAt.toLocal(), locale);

/// Pumps the screen over a root page, so pop is observable, and returns
/// the commands the fake controller received.
@Dependencies([BackupController, backupAccount, backupFrequency])
Future<List<Object>> _pump(
  WidgetTester tester, {
  BackupState state = const BackupState.idle(),
  Future<BackupAccount?> Function()? account,
  BackupFrequency frequency = BackupFrequency.off,
  Future<DriveBackup?> Function(Ref ref)? onConnect,
  Size size = const Size(390, 844),
  bool dialog = false,
  double textScale = 1,
  Locale? locale,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final calls = <Object>[];
  final container = ProviderContainer(
    retry: noProviderRetry,
    overrides: [
      backupControllerProvider.overrideWith(
        () =>
            _FakeBackupController(state, calls, onConnect ?? (_) async => null),
      ),
      backupAccountProvider.overrideWith(
        (ref) => (account ?? () async => _connected)(),
      ),
      backupFrequencyProvider.overrideWith((ref) => Stream.value(frequency)),
    ],
  );
  addTearDown(container.dispose);

  const screen = BackupScreen();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      // A fresh app per call, so one test can pump several states.
      key: UniqueKey(),
      container: container,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: textScaleBuilder(textScale),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => dialog
                        // As _AdaptiveFormRoute wraps it from 600dp: 560
                        // wide less the dialog's 24px inset, so 512.
                        ? Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: const Dialog(
                                insetPadding: EdgeInsets.all(24),
                                child: SizedBox.expand(child: screen),
                              ),
                            ),
                          )
                        : screen,
                  ),
                ),
                child: const Text('OPEN'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('OPEN'));
  await _settle(tester);
  // The connected body is the first to watch the frequency stream.
  await tester.pump();
  return calls;
}

/// Not pumpAndSettle: the spinners never settle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

@Dependencies([BackupController, backupAccount, backupFrequency])
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(BackupScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await _settle(tester);
}

/// Opens the row menu of backup [id] and picks [item].
@Dependencies([BackupController, backupAccount, backupFrequency])
Future<void> _choose(WidgetTester tester, String id, String item) async {
  await _scrollTo(tester, find.byKey(_menu(id)));
  await tester.tap(find.byKey(_menu(id)));
  await _settle(tester);
  await tester.tap(find.text(item));
  await _settle(tester);
}

Future<void> _confirm(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(FilledButton, label));
  await _settle(tester);
}

Future<void> _cancel(WidgetTester tester) async {
  await tester.tap(find.text(_en.commonCancel));
  await _settle(tester);
}

FilledButton _connectWidget(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(_connectButton));

FilledButton _backUpNowWidget(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(_backUpNow));

/// The connected body's Disconnect, on the account tile.
TextButton _accountDisconnect(WidgetTester tester) => tester.widget<TextButton>(
  find.descendant(
    of: find.byKey(_accountTile),
    matching: find.byType(TextButton),
  ),
);

TextButton _textButton(WidgetTester tester, String label) =>
    tester.widget<TextButton>(find.widgetWithText(TextButton, label));

PopupMenuButton<Object?> _menuWidget(WidgetTester tester, String id) =>
    tester.widget<PopupMenuButton<Object?>>(find.byKey(_menu(id)));

@Dependencies([BackupController, backupAccount, backupFrequency])
void main() {
  group('account', () {
    testWidgets('BS01: loading shows a spinner and no body', (tester) async {
      await _pump(tester, account: () => Completer<BackupAccount?>().future);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byKey(_connectButton), findsNothing);
      expect(find.byKey(_accountTile), findsNothing);
    });

    testWidgets('BS02: a load failure says so, and Retry reads it again '
        'behind a spinner', (tester) async {
      final retry = Completer<BackupAccount?>();
      var reads = 0;
      await _pump(
        tester,
        account: () async {
          if (reads++ > 0) return retry.future;
          throw Exception('drive');
        },
      );

      expect(find.text(_en.backupLoadFailed), findsOneWidget);
      expect(find.byKey(_connectButton), findsNothing);
      expect(reads, 1);

      await tester.tap(find.text(_en.backupRetry));
      await _settle(tester);
      expect(reads, 2);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(_en.backupRetry), findsNothing);

      retry.completeError(Exception('drive'));
      await _settle(tester);
      expect(find.text(_en.backupLoadFailed), findsOneWidget);
    });

    testWidgets('BS02b: Retry after a failed reload of the connected body '
        'shows a spinner too (AC8)', (tester) async {
      final retry = Completer<BackupAccount?>();
      var reads = 0;
      await _pump(
        tester,
        state: const BackupState.failed(BackupFailure.notAuthorized),
        account: () async => switch (reads++) {
          0 => _connected,
          1 => throw const BackupException(BackupFailure.noNetwork),
          _ => await retry.future,
        },
        // As _run does: Reconnect reloads the account.
        onConnect: (ref) async {
          ref.invalidate(backupAccountProvider);
          return null;
        },
      );
      await _scrollTo(tester, find.byKey(_reconnectButton));
      await tester.tap(find.byKey(_reconnectButton));
      await _settle(tester);
      expect(find.text(_en.backupLoadFailed), findsOneWidget);

      await tester.tap(find.text(_en.backupRetry));
      await _settle(tester);
      expect(reads, 3);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(_en.backupRetry), findsNothing);
    });

    testWidgets('BS03: an offline command shows its message under the load '
        'failure (AC8)', (tester) async {
      await _pump(
        tester,
        state: const BackupState.failed(BackupFailure.noNetwork),
        account: () async =>
            throw const BackupException(BackupFailure.noNetwork),
      );

      expect(find.text(_en.backupLoadFailed), findsOneWidget);
      expect(find.text(_en.backupFailedNoNetwork), findsOneWidget);
    });

    testWidgets('BS04: Disconnect on the load failure confirms, then '
        'disconnects', (tester) async {
      final calls = await _pump(
        tester,
        account: () async => throw Exception('drive'),
      );

      await tester.tap(find.text(_en.backupDisconnect));
      await _settle(tester);
      expect(find.text(_en.backupDisconnectConfirmTitle), findsOneWidget);
      await _confirm(tester, _en.backupDisconnect);

      expect(calls, ['disconnect']);
    });
  });

  group('not connected', () {
    testWidgets('BS05: shows the notes and Connect, and nothing else', (
      tester,
    ) async {
      final calls = await _pump(tester, account: () async => null);

      for (final line in [
        _en.backupIntro,
        _en.backupScopeNote,
        _en.backupPrivacyNote,
      ]) {
        expect(find.text(line), findsOneWidget);
      }
      expect(
        find.descendant(
          of: find.byKey(_connectButton),
          matching: find.text(_en.backupConnect),
        ),
        findsOneWidget,
      );
      expect(find.text(_en.backupReconnectNeeded), findsNothing);
      expect(find.text(_en.backupDisconnect), findsNothing);
      expect(find.byType(RadioListTile<BackupFrequency>), findsNothing);
      expect(find.byKey(_backUpNow), findsNothing);
      expect(find.text(_en.backupSectionList), findsNothing);

      await tester.tap(find.byKey(_connectButton));
      await _settle(tester);
      expect(calls, ['connect']);
    });

    for (final (label, before) in [
      ('Connect', null),
      ('Reconnect', _notAuthorized),
    ]) {
      testWidgets('BS05b: after $label, a spinner replaces the body until the '
          'account reloads', (tester) async {
        final reload = Completer<BackupAccount?>();
        var reads = 0;
        await _pump(
          tester,
          account: () async {
            if (reads++ > 0) return reload.future;
            if (before != null) throw before;
            return null;
          },
          // As _run does, with no backup to offer.
          onConnect: (ref) async {
            ref.invalidate(backupAccountProvider);
            return null;
          },
        );

        await tester.tap(find.byKey(_connectButton));
        await _settle(tester);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byKey(_connectButton), findsNothing);

        reload.complete(null);
        await _settle(tester);
        expect(find.byKey(_connectButton), findsOneWidget);
      });
    }

    testWidgets('BS06: a failure shows under Connect, except notAuthorized', (
      tester,
    ) async {
      await _pump(
        tester,
        state: const BackupState.failed(BackupFailure.unknown),
        account: () async => null,
      );
      expect(find.text(_en.errorSnackbarGeneric), findsOneWidget);

      await _pump(
        tester,
        state: const BackupState.failed(BackupFailure.notAuthorized),
        account: () async => null,
      );
      expect(find.text(_en.backupReconnectNeeded), findsNothing);
    });
  });

  group('reconnect', () {
    testWidgets('BS07: notAuthorized shows Reconnect, which connects', (
      tester,
    ) async {
      final calls = await _pump(
        tester,
        account: () async => throw _notAuthorized,
      );

      expect(find.text(_en.backupIntro), findsOneWidget);
      expect(find.text(_en.backupReconnectNeeded), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(_connectButton),
          matching: find.text(_en.backupReconnect),
        ),
        findsOneWidget,
      );
      expect(find.byKey(_backUpNow), findsNothing);

      await tester.tap(find.byKey(_connectButton));
      await _settle(tester);
      expect(calls, ['connect']);
    });

    testWidgets('BS08: Disconnect confirms, then disconnects', (tester) async {
      final calls = await _pump(
        tester,
        account: () async => throw _notAuthorized,
      );

      await tester.tap(find.text(_en.backupDisconnect));
      await _settle(tester);
      await _confirm(tester, _en.backupDisconnect);

      expect(calls, ['disconnect']);
    });
  });

  group('restore offer', () {
    for (final (label, state, account, button) in [
      ('Connect', const BackupState.idle(), null, _connectButton),
      (
        'the connected body\'s Reconnect',
        const BackupState.failed(BackupFailure.notAuthorized),
        _connected,
        _reconnectButton,
      ),
    ]) {
      @Dependencies([BackupController, backupAccount, backupFrequency])
      Future<List<Object>> pumpAndTap(
        WidgetTester tester,
        DriveBackup? offer,
      ) async {
        final calls = await _pump(
          tester,
          state: state,
          account: () async => account,
          onConnect: (_) async => offer,
        );
        await _scrollTo(tester, find.byKey(button));
        await tester.tap(find.byKey(button));
        await _settle(tester);
        return calls;
      }

      testWidgets('BS09: $label offers the backup, and Restore restores it', (
        tester,
      ) async {
        final calls = await pumpAndTap(tester, _other);

        expect(find.text(_en.backupRestoreOfferTitle), findsOneWidget);
        expect(
          find.text(
            _en.backupRestoreOfferBody(_date(_other), 'iOS', _other.appVersion),
          ),
          findsOneWidget,
        );
        await _confirm(tester, _en.backupRestore);

        expect(calls, ['connect', ('restore', 'other')]);
      });

      testWidgets('BS10: Cancel on the offer after $label restores nothing', (
        tester,
      ) async {
        final calls = await pumpAndTap(tester, _mine);

        expect(
          find.text(
            _en.backupRestoreOfferBody(
              _date(_mine),
              'Android',
              _mine.appVersion,
            ),
          ),
          findsOneWidget,
        );
        await _cancel(tester);

        expect(calls, ['connect']);
        expect(find.byType(AlertDialog), findsNothing);
      });

      testWidgets('BS11: $label with no backup to offer opens no dialog', (
        tester,
      ) async {
        final calls = await pumpAndTap(tester, null);

        expect(calls, ['connect']);
        expect(find.byType(AlertDialog), findsNothing);
      });
    }

    for (final (label, before) in [
      ('not-connected', null),
      ('reconnect', _notAuthorized),
    ]) {
      testWidgets('BS12: Restore still works after the $label body becomes '
          'the connected body behind the offer', (tester) async {
        var connected = false;
        final calls = await _pump(
          tester,
          account: () async {
            if (connected) return _connected;
            if (before != null) throw before;
            return null;
          },
          // As _run does: the account reloads before connect() returns.
          onConnect: (ref) async {
            connected = true;
            ref.invalidate(backupAccountProvider);
            return _other;
          },
        );

        await tester.tap(find.byKey(_connectButton));
        await _settle(tester);
        expect(find.text(_en.backupRestoreOfferTitle), findsOneWidget);
        expect(find.byKey(_accountTile), findsOneWidget);
        expect(find.byKey(_connectButton), findsNothing);
        await _confirm(tester, _en.backupRestore);

        expect(calls, ['connect', ('restore', 'other')]);
      });
    }
  });

  group('connected', () {
    testWidgets('BS13: shows the email and the frequency, and a tap sets it', (
      tester,
    ) async {
      final calls = await _pump(tester, frequency: BackupFrequency.weekly);

      expect(
        find.descendant(
          of: find.byKey(_accountTile),
          matching: find.text(_email),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<RadioGroup<BackupFrequency>>(
              find.byType(RadioGroup<BackupFrequency>),
            )
            .groupValue,
        BackupFrequency.weekly,
      );
      expect(find.text(_en.backupAutomaticNote), findsOneWidget);

      await tester.tap(find.text(_en.backupFrequencyDaily));
      await _settle(tester);
      expect(calls, [BackupFrequency.daily]);
    });

    for (final job in [
      BackupJob.connect,
      BackupJob.disconnect,
      BackupJob.backup,
      BackupJob.delete,
    ]) {
      testWidgets('BS14: the radio is disabled while ${job.name} works', (
        tester,
      ) async {
        final calls = await _pump(tester, state: BackupState.working(job));

        expect(
          tester
              .widgetList<ListTile>(
                find.descendant(
                  of: find.byType(RadioListTile<BackupFrequency>),
                  matching: find.byType(ListTile),
                ),
              )
              .map((tile) => tile.enabled),
          [false, false, false],
        );
        await tester.tap(find.text(_en.backupFrequencyDaily));
        await _settle(tester);
        expect(calls, isEmpty);
      });
    }

    for (final job in [
      BackupJob.connect,
      BackupJob.disconnect,
      BackupJob.delete,
    ]) {
      testWidgets('BS15: every action is disabled while ${job.name} works', (
        tester,
      ) async {
        await _pump(tester, state: BackupState.working(job));
        expect(_accountDisconnect(tester).onPressed, isNull);
        expect(_backUpNowWidget(tester).onPressed, isNull);
        await _scrollTo(tester, find.byKey(_menu('other')));
        expect(_menuWidget(tester, 'other').enabled, isFalse);

        await _pump(
          tester,
          state: BackupState.working(job),
          account: () async => null,
        );
        expect(_connectWidget(tester).onPressed, isNull);

        await _pump(
          tester,
          state: BackupState.working(job),
          account: () async => throw _notAuthorized,
        );
        expect(_connectWidget(tester).onPressed, isNull);
        expect(_textButton(tester, _en.backupDisconnect).onPressed, isNull);

        await _pump(
          tester,
          state: BackupState.working(job),
          account: () async => throw Exception('drive'),
        );
        expect(_textButton(tester, _en.backupRetry).onPressed, isNull);
        expect(_textButton(tester, _en.backupDisconnect).onPressed, isNull);
      });
    }

    testWidgets('BS16: Back up now backs up', (tester) async {
      final calls = await _pump(tester);

      expect(
        find.descendant(
          of: find.byKey(_backUpNow),
          matching: find.text(_en.backupNow),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_backUpNow));
      await _settle(tester);
      expect(calls, ['backUpNow']);
    });

    testWidgets('BS17: backing up shows its spinner and message, disables '
        'Disconnect and the menus, and allows pop', (tester) async {
      await _pump(tester, state: const BackupState.working(BackupJob.backup));

      expect(_backUpNowWidget(tester).onPressed, isNull);
      expect(
        find.descendant(
          of: find.byKey(_backUpNow),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(find.text(_en.backupBackingUp), findsOneWidget);
      expect(_accountDisconnect(tester).onPressed, isNull);
      await _scrollTo(tester, find.byKey(_menu('other')));
      expect(_menuWidget(tester, 'other').enabled, isFalse);

      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.byType(BackupScreen), findsNothing);
    });

    testWidgets('BS18: notAuthorized offers Reconnect, which connects', (
      tester,
    ) async {
      final calls = await _pump(
        tester,
        state: const BackupState.failed(BackupFailure.notAuthorized),
      );

      expect(find.text(_en.backupReconnectNeeded), findsOneWidget);
      await _scrollTo(tester, find.byKey(_reconnectButton));
      expect(
        find.descendant(
          of: find.byKey(_reconnectButton),
          matching: find.text(_en.backupReconnect),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_reconnectButton));
      await _settle(tester);
      expect(calls, ['connect']);
    });

    testWidgets('BS19: restoring shows Restoring… and blocks pop', (
      tester,
    ) async {
      await _pump(tester, state: const BackupState.working(BackupJob.restore));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(_en.backupRestoring), findsOneWidget);
      expect(find.byKey(_accountTile), findsNothing);

      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.byType(BackupScreen), findsOneWidget);
    });

    for (final failure in BackupFailure.values) {
      testWidgets('BS20: failed(${failure.name}) shows its message', (
        tester,
      ) async {
        await _pump(tester, state: BackupState.failed(failure));

        final text = switch (failure) {
          BackupFailure.noNetwork => _en.backupFailedNoNetwork,
          BackupFailure.storageFull => _en.backupFailedStorageFull,
          BackupFailure.notAuthorized => _en.backupReconnectNeeded,
          BackupFailure.newerSchema => _en.backupFailedNewerSchema,
          BackupFailure.corrupt => _en.backupFailedCorrupt,
          BackupFailure.unknown => _en.errorSnackbarGeneric,
        };
        expect(find.text(text), findsOneWidget);
      });
    }
  });

  group('list', () {
    testWidgets('BS21: an empty account says so, and has no last backup', (
      tester,
    ) async {
      await _pump(
        tester,
        account: () async => (email: _email, backups: <DriveBackup>[]),
      );

      await _scrollTo(tester, find.text(_en.backupListEmpty));
      expect(find.text(_en.backupNoBackupYet), findsOneWidget);
      // Each row's menu icon.
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('BS22: rows show their date and details in order, and the '
        'last backup comes from this device\'s newest row', (tester) async {
      // A prune that did not finish leaves an older row from this device.
      final DriveBackup older = (
        id: 'mine-older',
        deviceId: 'device-1',
        createdAt: DateTime.utc(2026, 11, 20, 7),
        platform: 'android',
        appVersion: '0.10.3',
        sizeBytes: 1048576, // 1.0 MB
        isThisDevice: true,
        restorable: true,
      );
      await _pump(
        tester,
        account: () async =>
            (email: _email, backups: [..._connected.backups, older]),
      );

      expect(
        find.text(_en.backupLastBackup(_date(_mine), '1.2')),
        findsOneWidget,
      );
      await _scrollTo(tester, find.byKey(_entry('mine')));
      final other = find.byKey(_entry('other'));
      final mine = find.byKey(_entry('mine'));
      expect(
        find.descendant(of: other, matching: find.text(_date(_other))),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: other,
          matching: find.text(_en.backupEntryDetails('iOS', '0.10.5', '2.4')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: mine, matching: find.text(_date(_mine))),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: mine,
          matching: find.text(
            '${_en.backupThisDevice} · '
            '${_en.backupEntryDetails('Android', '0.10.4', '1.2')}',
          ),
        ),
        findsOneWidget,
      );
      expect(tester.getTopLeft(other).dy, lessThan(tester.getTopLeft(mine).dy));
    });

    testWidgets('BS23: without a row from this device, there is no last '
        'backup', (tester) async {
      await _pump(
        tester,
        account: () async => (email: _email, backups: [_other]),
      );

      expect(find.text(_en.backupNoBackupYet), findsOneWidget);
    });

    testWidgets('BS24: a backup from a newer Ledgerly says to update and '
        'cannot be restored', (tester) async {
      await _pump(tester);

      await _scrollTo(tester, find.byKey(_entry('too-new')));
      expect(
        find.descendant(
          of: find.byKey(_entry('too-new')),
          matching: find.textContaining(_en.backupEntryNeedsUpdate),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_menu('too-new')));
      await _settle(tester);
      expect(find.text(_en.backupRestore), findsNothing);
      expect(find.text(_en.commonDelete), findsOneWidget);
    });

    testWidgets('BS25: Restore confirms, then restores that backup', (
      tester,
    ) async {
      final calls = await _pump(tester);

      await _choose(tester, 'other', _en.backupRestore);
      expect(find.text(_en.backupRestoreConfirmTitle), findsOneWidget);
      expect(
        find.text(_en.backupRestoreConfirmBody(_date(_other))),
        findsOneWidget,
      );
      await _confirm(tester, _en.backupRestore);

      expect(calls, [('restore', 'other')]);
    });

    testWidgets('BS26: Cancel on the Restore confirm restores nothing', (
      tester,
    ) async {
      final calls = await _pump(tester);

      await _choose(tester, 'other', _en.backupRestore);
      await _cancel(tester);

      expect(calls, isEmpty);
    });

    testWidgets('BS27: Delete confirms, then deletes that backup', (
      tester,
    ) async {
      final calls = await _pump(tester);

      await _choose(tester, 'mine', _en.commonDelete);
      expect(find.text(_en.backupDeleteConfirmTitle), findsOneWidget);
      expect(
        find.text(_en.backupDeleteConfirmBody(_date(_mine))),
        findsOneWidget,
      );
      await _confirm(tester, _en.commonDelete);

      expect(calls, [('delete', 'mine')]);
    });

    testWidgets('BS28: Disconnect confirms that it is this device only, then '
        'disconnects', (tester) async {
      final calls = await _pump(tester);

      await tester.tap(
        find.descendant(
          of: find.byKey(_accountTile),
          matching: find.text(_en.backupDisconnect),
        ),
      );
      await _settle(tester);
      expect(find.text(_en.backupDisconnectConfirmTitle), findsOneWidget);
      expect(find.text(_en.backupDisconnectConfirmBody), findsOneWidget);
      expect(_en.backupDisconnectConfirmBody, contains('this device only'));
      await _confirm(tester, _en.backupDisconnect);

      expect(calls, ['disconnect']);
    });
  });

  group('a backup that starts while a confirm is open', () {
    @Dependencies([BackupController, backupAccount, backupFrequency])
    void startBackup(WidgetTester tester) {
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BackupScreen)),
      );
      (container.read(
        backupControllerProvider.notifier,
      ) as _FakeBackupController).startBackup();
    }

    // The controller ignores a command while one works, so the screen
    // says to try again rather than dropping the confirmed one silently.
    for (final (label, open, confirm) in [
      (
        'Restore',
        (WidgetTester t) => _choose(t, 'other', _en.backupRestore),
        _en.backupRestore,
      ),
      (
        'Delete',
        (WidgetTester t) => _choose(t, 'mine', _en.commonDelete),
        _en.commonDelete,
      ),
      (
        'Disconnect',
        (WidgetTester t) async {
          await t.tap(
            find.descendant(
              of: find.byKey(_accountTile),
              matching: find.text(_en.backupDisconnect),
            ),
          );
          await _settle(t);
        },
        _en.backupDisconnect,
      ),
    ]) {
      testWidgets('BS31: a confirmed $label says a backup is running, and '
          'runs nothing', (tester) async {
        final calls = await _pump(tester);
        await open(tester);

        startBackup(tester);
        await _settle(tester);
        await _confirm(tester, confirm);

        expect(calls, isEmpty);
        expect(find.text(_en.backupBusy), findsOneWidget);
      });
    }

    testWidgets('BS32: the restore offer after Connect says a backup is '
        'running, and restores nothing', (tester) async {
      final calls = await _pump(
        tester,
        account: () async => null,
        onConnect: (_) async => _other,
      );
      await tester.tap(find.byKey(_connectButton));
      await _settle(tester);

      startBackup(tester);
      await _settle(tester);
      await _confirm(tester, _en.backupRestore);

      expect(calls, ['connect']);
      expect(find.text(_en.backupBusy), findsOneWidget);
    });

    // A backup that also finishes re-lists the account: its new file sorts
    // first and the pruned one goes, so the row that opened the dialog is
    // gone when the user confirms.
    @Dependencies([BackupController, backupAccount, backupFrequency])
    void relist(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(BackupScreen)))
            .invalidate(backupAccountProvider);

    testWidgets('BS33: Restore still runs after a backup replaces its row '
        'behind the confirm', (tester) async {
      var account = _connected;
      final calls = await _pump(tester, account: () async => account);
      await _choose(tester, 'other', _en.backupRestore);

      account = (
        email: _email,
        backups: [
          (
            id: 'mine-new',
            deviceId: 'device-1',
            createdAt: DateTime.utc(2026, 11, 25, 8),
            platform: 'android',
            appVersion: '0.10.4',
            sizeBytes: 1258291,
            isThisDevice: true,
            restorable: true,
          ),
          _other,
          _tooNew,
        ],
      );
      relist(tester);
      await _settle(tester);
      await _confirm(tester, _en.backupRestore);

      expect(calls, [('restore', 'other')]);
    });
  });

  for (final (label, size, dialog, width) in [
    ('390x844', const Size(390, 844), false, 390.0),
    ('1000x800 in the 560-wide dialog', const Size(1000, 800), true, 512.0),
  ]) {
    testWidgets('BS29: 2x text scale at $label', (tester) async {
      await _pump(
        tester,
        state: const BackupState.failed(BackupFailure.notAuthorized),
        size: size,
        dialog: dialog,
        textScale: 2,
      );
      expect(tester.getSize(find.byType(BackupScreen)).width, width);
      expect(tester.takeException(), isNull);
      await _scrollTo(tester, find.byKey(_accountTile));
      expect(tester.getSize(find.byKey(_accountTile)).width, width);
      await _scrollTo(tester, find.byKey(_reconnectButton));
      expect(tester.takeException(), isNull);
      final button = tester.getRect(find.byKey(_backUpNow));
      expect(button.width, width - 32);
      expect(
        button.height,
        greaterThanOrEqualTo(
          tester
              .getSize(
                find.descendant(
                  of: find.byKey(_backUpNow),
                  matching: find.text(_en.backupNow),
                ),
              )
              .height,
        ),
      );

      await _scrollTo(tester, find.byKey(_entry('too-new')));
      expect(tester.takeException(), isNull);
      final last = tester.getRect(find.byKey(_entry('too-new')));
      expect(last.width, width);
      expect(
        last.contains(tester.getRect(find.text(_date(_tooNew))).bottomLeft),
        isTrue,
      );

      await _pump(
        tester,
        account: () async => throw _notAuthorized,
        size: size,
        dialog: dialog,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await _scrollTo(tester, find.byKey(_connectButton));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byKey(_connectButton)).width, width - 48);
    });
  }

  testWidgets('BS30: renders in zh_TW', (tester) async {
    final zh = lookupAppLocalizations(const Locale('zh', 'TW'));
    await _pump(tester, locale: const Locale('zh', 'TW'));

    expect(find.text(zh.backupTitle), findsOneWidget);
    expect(find.text(zh.backupSectionAccount), findsOneWidget);
    expect(
      find.text(zh.backupLastBackup(_date(_mine, 'zh_TW'), '1.2')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
