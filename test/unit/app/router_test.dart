// M4 §7.7 — Router redirect state machine tests.
//
// Uses `testWidgets` with an explicit `ProviderContainer` override so the
// `routerProvider` reads a pre-seeded `SplashGateSnapshot` whose state is
// controlled by each test case. No live DB interaction required.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/providers/default_currency_provider.dart';
import 'package:ledgerly/app/providers/locale_provider.dart';
import 'package:ledgerly/app/providers/exchange_rates_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/app/router.dart';
import 'package:ledgerly/app/providers/splash_redirect_provider.dart';
import 'package:ledgerly/app/providers/theme_provider.dart';
import 'package:ledgerly/ui/core/widgets/adaptive_shell.dart';
import 'package:ledgerly/ui/features/accounts/views/account_form_screen.dart';
import 'package:ledgerly/ui/features/analysis/views/analysis_screen.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_controller.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/account_filter_providers.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_net_total_providers.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_providers.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_selection_controller.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/slice_drilldown_controller.dart';
import 'package:ledgerly/ui/features/analysis/search/view_models/analysis_controller.dart';
import 'package:ledgerly/ui/features/analysis/search/view_models/analysis_providers.dart';
import 'package:ledgerly/ui/features/categories/view_models/categories_controller.dart';
import 'package:ledgerly/ui/features/home/view_models/home_controller.dart';
import 'package:ledgerly/ui/features/home/views/home_screen.dart';
import 'package:ledgerly/ui/features/home/view_models/pending_controller.dart';
import 'package:ledgerly/ui/features/home/views/pending_snack_bars.dart';
import 'package:ledgerly/ui/features/home/views/pending_transactions_screen.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_controller.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_providers.dart';
import 'package:ledgerly/ui/features/settings/backup/views/backup_screen.dart';
import 'package:ledgerly/ui/features/shopping_list/view_models/shopping_list_controller.dart';
import 'package:ledgerly/ui/features/shopping_list/view_models/shopping_list_providers.dart';
import 'package:ledgerly/ui/features/shopping_list/views/shopping_list_screen.dart';
import 'package:ledgerly/ui/features/splash/view_models/splash_controller.dart';
import 'package:ledgerly/ui/features/splash/views/splash_screen.dart';
import 'package:ledgerly/ui/features/transactions/view_models/transaction_form_controller.dart';
import 'package:ledgerly/ui/features/transactions/view_models/transaction_form_state.dart';
import 'package:ledgerly/ui/features/transactions/views/transaction_form_screen.dart';

import '../../support/test_app.dart';

import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_range_providers.dart';

@Dependencies([
  router,
  splashGateSnapshot,
  splashStartDate,
  splashClock,
  SplashController,
  HomeController,
  PendingController,
  shoppingListTotalCount,
  initialDefaultCurrency,
  defaultCurrency,
  ShoppingListController,
  shoppingListCategoryById,
  shoppingListAccountById,
  shoppingListCurrencyByCode,
  AnalysisController,
  ChartsSelectionController,
  ChartsController,
  chartsCurrenciesByCode,
  SliceDrilldownController,
  analysisCategoriesById,
  analysisAccountsById,
  chartsFxStatus,
  exchangeRates,
  themeMode,
  userLocalePreference,
  exchangeRateRepository,
  chartsNetTotal,
  chartsAccountFilterOptions,
  chartsRange,
  chartsDateBounds,
  TransactionFormController,
  categoriesByType,
  BackupController,
  backupAccount,
  backupFrequency,
])
void main() {
  group('router redirect', () {
    testWidgets('splashEnabled=true: / → /splash', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: true, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('splashEnabled=false: / → /home (G10)', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
      // One snackbar host above the shell receives every pending effect.
      expect(
        find.ancestor(
          of: find.byType(AdaptiveShell),
          matching: find.byType(PendingSnackBars),
        ),
        findsOneWidget,
      );
    });

    testWidgets('splashEnabled=false: /splash → /home', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/splash');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });

    testWidgets('/home/add uses a root modal route', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/home/add');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final leaf = router.routerDelegate.currentConfiguration.last;
      expect(leaf.matchedLocation, '/home/add');
      expect(leaf.route, isA<GoRoute>());
      expect(leaf.route.parentNavigatorKey, isNotNull);
    });

    testWidgets('/home/add renders inside a dialog on >=600dp', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = newTestAppDatabase();
      addTearDown(db.close);
      await tester.runAsync(() => runTestSeed(db));
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/home/add');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
    });

    testWidgets('/home/add stays full-screen below 600dp', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = newTestAppDatabase();
      addTearDown(db.close);
      await tester.runAsync(() => runTestSeed(db));
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/home/add');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
    });

    // The test database stores no backup_account_email, so the real
    // backupAccountProvider returns null without a google_sign_in call and
    // the not-connected body replaces the spinner (AC1).
    testWidgets('/settings/backup uses a root modal route', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      await tester.runAsync(() => runTestSeed(db));
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/settings/backup');

      await tester.pumpWidget(buildTestApp(container: container));
      await pumpUntilFound(tester, find.text('Connect Google account'));

      final leaf = router.routerDelegate.currentConfiguration.last;
      expect(leaf.matchedLocation, '/settings/backup');
      expect(leaf.route.parentNavigatorKey, isNotNull);
      expect(
        (ModalRoute.of(tester.element(find.byType(BackupScreen)))!
                as PageRoute<void>)
            .fullscreenDialog,
        isTrue,
      );
    });

    for (final (size, dialog) in [
      (const Size(1000, 800), findsOneWidget),
      (const Size(390, 844), findsNothing),
    ]) {
      testWidgets('/settings/backup at ${size.width.toInt()} wide renders '
          '${dialog == findsNothing ? 'full-screen' : 'inside a dialog'}', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final db = newTestAppDatabase();
        addTearDown(db.close);
        await tester.runAsync(() => runTestSeed(db));
        final container = makeTestContainer(
          db: db,
          extraOverrides: [
            splashGateSnapshotProvider.overrideWithValue(
              SplashGateSnapshot.withInitial(enabled: false, startDate: null),
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(routerProvider);
        addTearDown(router.dispose);
        router.go('/settings/backup');

        await tester.pumpWidget(buildTestApp(container: container));
        await pumpUntilFound(tester, find.text('Connect Google account'));

        expect(find.byType(BackupScreen), findsOneWidget);
        expect(find.byType(Dialog), dialog);
      });
    }

    for (final (label, extra, matcher) in [
      (
        'no extra → Add',
        null,
        isA<AddTransactionMode>().having(
          (m) => m.initialDate,
          'initialDate',
          isNull,
        ),
      ),
      (
        'initialDate extra → Add on that day',
        <String, Object>{'initialDate': DateTime(2026, 3, 4)},
        isA<AddTransactionMode>().having(
          (m) => m.initialDate,
          'initialDate',
          DateTime(2026, 3, 4),
        ),
      ),
      (
        'unknown extra keys are ignored',
        <String, Object>{'unknownKey': 99, 'initialDate': DateTime(2026, 3, 4)},
        isA<AddTransactionMode>().having(
          (m) => m.initialDate,
          'initialDate',
          DateTime(2026, 3, 4),
        ),
      ),
      (
        'wrongly typed extras are ignored',
        <String, Object>{'initialDate': 'today'},
        isA<AddTransactionMode>().having(
          (m) => m.initialDate,
          'initialDate',
          isNull,
        ),
      ),
    ]) {
      testWidgets('/home/add maps route extras to a form mode: $label', (
        tester,
      ) async {
        final db = newTestAppDatabase();
        addTearDown(db.close);
        final container = makeTestContainer(
          db: db,
          extraOverrides: [
            splashGateSnapshotProvider.overrideWithValue(
              SplashGateSnapshot.withInitial(enabled: false, startDate: null),
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(routerProvider);
        addTearDown(router.dispose);
        router.go('/home/add', extra: extra);

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        final screen = tester.widget<TransactionFormScreen>(
          find.byType(TransactionFormScreen),
        );
        expect(screen.mode, matcher);
      });
    }

    testWidgets('/home/edit/:id opens the form in Edit mode', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/home/edit/7');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final screen = tester.widget<TransactionFormScreen>(
        find.byType(TransactionFormScreen),
      );
      expect(
        screen.mode,
        isA<EditTransactionMode>().having(
          (m) => m.transactionId,
          'transactionId',
          7,
        ),
      );
    });

    testWidgets(
      '/settings/manage-accounts/new uses a root modal route and renders the form',
      (tester) async {
        final db = newTestAppDatabase();
        addTearDown(db.close);
        await tester.runAsync(() => runTestSeed(db));
        final container = makeTestContainer(
          db: db,
          extraOverrides: [
            splashGateSnapshotProvider.overrideWithValue(
              SplashGateSnapshot.withInitial(enabled: false, startDate: null),
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(routerProvider);
        addTearDown(router.dispose);
        router.go('/settings/manage-accounts/new');

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        final leaf = router.routerDelegate.currentConfiguration.last;
        expect(leaf.matchedLocation, '/settings/manage-accounts/new');
        expect(leaf.route.parentNavigatorKey, isNotNull);
        expect(find.byType(AccountFormScreen), findsOneWidget);
        expect(find.byType(AnalysisScreen), findsNothing);
      },
    );

    testWidgets('/home/edit/:id rejects invalid ids safely', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/home/edit/not-a-number');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '/settings/manage-accounts/not-a-number rejects invalid ids safely',
      (tester) async {
        final db = newTestAppDatabase();
        addTearDown(db.close);
        await tester.runAsync(() => runTestSeed(db));
        final container = makeTestContainer(
          db: db,
          extraOverrides: [
            splashGateSnapshotProvider.overrideWithValue(
              SplashGateSnapshot.withInitial(enabled: false, startDate: null),
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(routerProvider);
        addTearDown(router.dispose);
        router.go('/settings/manage-accounts/not-a-number');

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        final leaf = router.routerDelegate.currentConfiguration.last;
        expect(leaf.matchedLocation, '/settings');
        expect(find.byType(AnalysisScreen), findsNothing);
        expect(find.byType(AccountFormScreen), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    // RT01 — /home/shopping-list renders ShoppingListScreen
    testWidgets('RT01: /home/shopping-list renders ShoppingListScreen', (
      tester,
    ) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      await tester.runAsync(() => runTestSeed(db));
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/home/shopping-list');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final leaf = router.routerDelegate.currentConfiguration.last;
      expect(leaf.matchedLocation, '/home/shopping-list');
      expect(find.byType(ShoppingListScreen), findsOneWidget);
      expect(find.byType(AccountFormScreen), findsNothing);
    });

    // go_router 18 builds a MaterialPage for plain `builder:` routes only when
    // it finds `package:material_ui`'s MaterialApp; otherwise it falls back to
    // NoTransitionPage. Non-modal routes and the shell must stay on Material
    // pages (push transitions, iOS back-swipe).
    testWidgets('pushed and shell routes use MaterialPage', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      await tester.runAsync(() => runTestSeed(db));
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/home/shopping-list?from=test');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      Object? pageOf(Type widget) =>
          ModalRoute.of(tester.element(find.byType(widget)))!.settings;
      expect(pageOf(AdaptiveShell), isA<MaterialPage<void>>());
      final page = pageOf(ShoppingListScreen)! as MaterialPage<void>;
      expect(page.name, 'shopping-list');
      expect(page.arguments, {'from': 'test'});
    });

    testWidgets('/settings/pending renders PendingTransactionsScreen in the '
        'shell', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      await tester.runAsync(() => runTestSeed(db));
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/settings/pending');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final leaf = router.routerDelegate.currentConfiguration.last;
      expect(leaf.matchedLocation, '/settings/pending');
      expect(find.byType(PendingTransactionsScreen), findsOneWidget);
      expect(
        ModalRoute.of(tester.element(find.byType(PendingTransactionsScreen)))!
            .settings,
        isA<MaterialPage<void>>(),
      );
      expect(find.byType(PendingSnackBars), findsOneWidget);
    });

    // go_router 18.1.2 claimed system back for the hidden Settings branch's
    // sub-route, so back on Home did nothing instead of leaving the app.
    testWidgets('system back on Home is not swallowed by another branch '
        'sub-route', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      await tester.runAsync(() => runTestSeed(db));
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/settings/categories');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();
      tester
          .state<StatefulNavigationShellState>(
            find.byType(StatefulNavigationShell),
          )
          .goBranch(0);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(await router.routerDelegate.popRoute(), isFalse);
    });

    // RT02 — /home/shopping-list/:id routes to the form (root navigator)
    // We pump the widget first (so the router initialises), then navigate to
    // the route, then pump once to apply the navigation — but before
    // pumpAndSettle so the async draft-not-found pop hasn't fired yet.
    testWidgets('RT02: /home/shopping-list/123 uses root navigator', (
      tester,
    ) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);

      // Build the widget first so the router is initialised.
      await tester.pumpWidget(buildTestApp(container: container));
      // Navigate after the router is live.
      router.go('/home/shopping-list/123');
      // One pump to apply the navigation frame.
      await tester.pump();

      final leaf = router.routerDelegate.currentConfiguration.last;
      expect(leaf.matchedLocation, '/home/shopping-list/123');
      expect(leaf.route.parentNavigatorKey, isNotNull);
    });

    // RT03 — /home/shopping-list/abc (non-parsable) redirects
    testWidgets(
      'RT03: /home/shopping-list/abc redirects to /home/shopping-list',
      (tester) async {
        final db = newTestAppDatabase();
        addTearDown(db.close);
        await tester.runAsync(() => runTestSeed(db));
        final container = makeTestContainer(
          db: db,
          extraOverrides: [
            splashGateSnapshotProvider.overrideWithValue(
              SplashGateSnapshot.withInitial(enabled: false, startDate: null),
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(routerProvider);
        addTearDown(router.dispose);
        router.go('/home/shopping-list/abc');

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        final leaf = router.routerDelegate.currentConfiguration.last;
        expect(leaf.matchedLocation, '/home/shopping-list');
        expect(find.byType(ShoppingListScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    // RT04 — collapsed into RT02 (same route, different literal id; all
    // three assertions are already covered by RT02).

    // RT05 — issue #147: `new` is not an item id for the :itemId redirect.
    testWidgets(
      'RT05: /home/shopping-list/new opens the form in shopping-list mode',
      (tester) async {
        final db = newTestAppDatabase();
        addTearDown(db.close);
        final container = makeTestContainer(
          db: db,
          extraOverrides: [
            splashGateSnapshotProvider.overrideWithValue(
              SplashGateSnapshot.withInitial(enabled: false, startDate: null),
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(routerProvider);
        addTearDown(router.dispose);

        router.go('/home/shopping-list/new');

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        final leaf = router.routerDelegate.currentConfiguration.last;
        expect(leaf.matchedLocation, '/home/shopping-list/new');
        expect(leaf.route.parentNavigatorKey, isNotNull);
        final form = tester.widget<TransactionFormScreen>(
          find.byType(TransactionFormScreen),
        );
        expect(form.mode, isA<AddShoppingListDraftMode>());
      },
    );

    testWidgets('/analysis renders AnalysisScreen', (tester) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      await tester.runAsync(() => runTestSeed(db));
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/analysis');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(AnalysisScreen), findsOneWidget);
    });

    testWidgets('invalid analysis detail id redirects to /analysis', (
      tester,
    ) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/analysis/search/abc?q=coffee&c=USD');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final leaf = router.routerDelegate.currentConfiguration.last;
      expect(leaf.matchedLocation, '/analysis');
      expect(find.byType(AnalysisScreen), findsOneWidget);
    });

    testWidgets('empty analysis detail query redirects to /analysis', (
      tester,
    ) async {
      final db = newTestAppDatabase();
      addTearDown(db.close);
      final container = makeTestContainer(
        db: db,
        extraOverrides: [
          splashGateSnapshotProvider.overrideWithValue(
            SplashGateSnapshot.withInitial(enabled: false, startDate: null),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/analysis/search/5?q=&c=USD');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final leaf = router.routerDelegate.currentConfiguration.last;
      expect(leaf.matchedLocation, '/analysis');
    });

    testWidgets(
      'whitespace-only analysis detail currency redirects to /analysis',
      (tester) async {
        final db = newTestAppDatabase();
        addTearDown(db.close);
        final container = makeTestContainer(
          db: db,
          extraOverrides: [
            splashGateSnapshotProvider.overrideWithValue(
              SplashGateSnapshot.withInitial(enabled: false, startDate: null),
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(routerProvider);
        addTearDown(router.dispose);
        router.go('/analysis/search/5?q=coffee&c=%20%20');

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        final leaf = router.routerDelegate.currentConfiguration.last;
        expect(leaf.matchedLocation, '/analysis');
      },
    );

    testWidgets(
      'splashEnabled=true with startDate set: /splash shows Enter CTA',
      (tester) async {
        final db = newTestAppDatabase();
        addTearDown(db.close);

        final container = makeTestContainer(
          db: db,
          extraOverrides: [
            splashGateSnapshotProvider.overrideWithValue(
              SplashGateSnapshot.withInitial(
                enabled: true,
                startDate: DateTime(2025, 1, 1),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(buildTestApp(container: container));
        await tester.pumpAndSettle();

        expect(find.byType(SplashScreen), findsOneWidget);
        expect(find.text('Enter'), findsOneWidget);
        expect(find.text('Set start date'), findsNothing);
      },
    );
  });
}
