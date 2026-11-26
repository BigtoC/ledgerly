// Pins App's automatic backup triggers (D-17): one due check after the
// first frame and the startup FX refresh, and one each time the app comes
// back from the background (`onShow`), but none on a bare resume (the
// notification shade). The controller's working guard keeps it to one
// backup at a time, and writing `last_backup_at` starts nothing.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/providers/locale_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/app/providers/service_providers.dart';
import 'package:ledgerly/app/providers/splash_redirect_provider.dart';
import 'package:ledgerly/app/providers/theme_provider.dart';
import 'package:ledgerly/app/router.dart';
import 'package:ledgerly/data/database/app_database.dart';
import 'package:ledgerly/data/repositories/backup_repository.dart';
import 'package:ledgerly/data/services/exchange_rate_service.dart';
import 'package:ledgerly/data/services/google_auth_service.dart';
import 'package:ledgerly/domain/models/drive_backup.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_controller.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_state.dart';

import '../../support/test_app.dart';

class _MockBackupRepository extends Mock implements BackupRepository {}

class _MockExchangeRateService extends Mock implements ExchangeRateService {}

class _MockGoogleAuthService extends Mock implements GoogleAuthService {}

/// Moves the app through [states], as the platform reports them.
void _lifecycle(WidgetTester tester, List<AppLifecycleState> states) {
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

@Dependencies([
  router,
  themeMode,
  userLocalePreference,
  exchangeRateRepository,
  BackupController,
  userPreferencesRepository,
])
void main() {
  late AppDatabase db;
  late _MockBackupRepository repo;

  setUp(() async {
    db = newTestAppDatabase();
    addTearDown(db.close);
    await runTestSeed(db);
    repo = _MockBackupRepository();
    when(() => repo.isDue()).thenAnswer((_) async => true);
    when(() => repo.backUp()).thenAnswer((_) async {});
  });

  /// A container for App that backs up through the mock repository, or
  /// through the real one over [auth] when given, and fetches rates from
  /// [fx].
  ProviderContainer appContainer({
    GoogleAuthService? auth,
    ExchangeRateService? fx,
  }) {
    final container = makeTestContainer(
      db: db,
      extraOverrides: [
        splashGateSnapshotProvider.overrideWithValue(
          SplashGateSnapshot.withInitial(enabled: false, startDate: null),
        ),
        if (auth == null)
          backupRepositoryProvider.overrideWithValue(repo)
        else
          googleAuthServiceProvider.overrideWithValue(auth),
        if (fx != null) exchangeRateServiceProvider.overrideWithValue(fx),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Pumps App on [container], past its first frame.
  @Dependencies([
    router,
    themeMode,
    userLocalePreference,
    exchangeRateRepository,
    BackupController,
  ])
  Future<void> pumpApp(WidgetTester tester, ProviderContainer container) async {
    await tester.pumpWidget(buildTestApp(container: container));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// An FX service whose fetch waits for [gate], with a foreign-currency
  /// account so the startup refresh has a pair to fetch.
  Future<ExchangeRateService> gatedFx(
    WidgetTester tester,
    Completer<List<FetchedRate>> gate,
  ) async {
    await tester.runAsync(
      () async => createTestAccount(
        db,
        name: 'Euro cash',
        currencyCode: 'EUR',
        accountTypeId: await getAccountTypeId(db, 'accountType.cash'),
      ),
    );
    final fx = _MockExchangeRateService();
    when(() => fx.fetchRates(any())).thenAnswer((_) => gate.future);
    return fx;
  }

  testWidgets('backs up once, after the first frame and the startup FX '
      'refresh, when one is due', (tester) async {
    final gate = Completer<List<FetchedRate>>();
    await pumpApp(tester, appContainer(fx: await gatedFx(tester, gate)));

    verify(() => repo.isDue()).called(1);
    verifyNever(() => repo.backUp());

    gate.complete(const []);
    await tester.pumpAndSettle();
    verify(() => repo.backUp()).called(1);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    verifyNever(() => repo.backUp());
  });

  testWidgets('starts no backup and waits for nothing when none is due', (
    tester,
  ) async {
    when(() => repo.isDue()).thenAnswer((_) async => false);
    // The startup refresh never settles, so a wait would leave the 30 s
    // timer pending and fail the test.
    await pumpApp(
      tester,
      appContainer(fx: await gatedFx(tester, Completer<List<FetchedRate>>())),
    );

    verify(() => repo.isDue()).called(1);
    verifyNever(() => repo.backUp());
  });

  testWidgets('a device that is not connected makes no google_sign_in call', (
    tester,
  ) async {
    final auth = _MockGoogleAuthService();
    final container = appContainer(auth: auth);
    await tester.runAsync(
      () => container
          .read(userPreferencesRepositoryProvider)
          .setBackupFrequency(BackupFrequency.daily),
    );
    final states = <BackupState>[];
    container.listen(backupControllerProvider, (_, s) => states.add(s));
    await pumpApp(tester, container);
    await tester.pumpAndSettle();

    verifyZeroInteractions(auth);
    expect(states, isEmpty);
  });

  testWidgets('backs up when the app comes back from the background and one '
      'is due, and checks nothing when it leaves', (tester) async {
    when(() => repo.isDue()).thenAnswer((_) async => false);
    await pumpApp(tester, appContainer());
    verify(() => repo.isDue()).called(1);

    _lifecycle(tester, const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
    ]);
    await tester.pump();
    verifyNever(() => repo.isDue());

    when(() => repo.isDue()).thenAnswer((_) async => true);
    _lifecycle(tester, const [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pump();
    // Before and after the wait for the startup refresh, which has settled.
    verify(() => repo.isDue()).called(2);
    verify(() => repo.backUp()).called(1);
  });

  testWidgets('a bare resume (the notification shade) checks nothing', (
    tester,
  ) async {
    when(() => repo.isDue()).thenAnswer((_) async => false);
    await pumpApp(tester, appContainer());
    verify(() => repo.isDue()).called(1);

    _lifecycle(tester, const [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pump();

    verifyNever(() => repo.isDue());
  });

  testWidgets('coming back while a backup runs starts no second one', (
    tester,
  ) async {
    final backup = Completer<void>();
    when(() => repo.backUp()).thenAnswer((_) => backup.future);
    await pumpApp(tester, appContainer());
    verify(() => repo.backUp()).called(1);

    _lifecycle(tester, const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pump();
    verifyNever(() => repo.backUp());

    backup.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    verifyNever(() => repo.backUp());
  });

  testWidgets('writing last_backup_at starts no backup', (tester) async {
    final container = appContainer();
    await pumpApp(tester, container);
    verify(() => repo.backUp()).called(1);

    // After the backup, so the working guard cannot hide a trigger.
    await tester.runAsync(
      () => container
          .read(userPreferencesRepositoryProvider)
          .setLastBackupAt(DateTime.now()),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    verifyNever(() => repo.backUp());
  });
}
