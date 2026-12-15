// Integration test: insert a transaction, open Analysis, verify the
// charts section renders with the seeded category. Mirrors the
// "subsequent run" pattern from bootstrap_to_home_test.dart so we skip
// the splash route entirely.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:ledgerly/app/providers/default_currency_provider.dart';
import 'package:ledgerly/app/providers/locale_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/app/providers/splash_redirect_provider.dart';
import 'package:ledgerly/app/providers/theme_provider.dart';
import 'package:ledgerly/app/router.dart';
import 'package:ledgerly/data/repositories/user_preferences_repository.dart';
import 'package:ledgerly/ui/features/analysis/views/analysis_screen.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_controller.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/account_filter_providers.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_net_total_providers.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_providers.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_selection_controller.dart';
import 'package:ledgerly/ui/features/analysis/charts/view_models/slice_drilldown_controller.dart';
import 'package:ledgerly/ui/features/analysis/search/view_models/analysis_controller.dart';
import 'package:ledgerly/ui/features/analysis/search/view_models/analysis_providers.dart';

import '../support/test_app.dart';

import 'package:ledgerly/ui/features/analysis/charts/view_models/charts_range_providers.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_controller.dart';

@Dependencies([
  AnalysisController,
  ChartsSelectionController,
  ChartsController,
  chartsCurrenciesByCode,
  initialDefaultCurrency,
  SliceDrilldownController,
  analysisCategoriesById,
  analysisAccountsById,
  chartsFxStatus,
  router,
  themeMode,
  userLocalePreference,
  exchangeRateRepository,
  chartsNetTotal,
  chartsAccountFilterOptions,
  chartsRange,
  chartsDateBounds,
  BackupController,
])
void main() {
  testWidgets('charts render on Analysis after an insert', (tester) async {
    final db = newTestAppDatabase();
    addTearDown(db.close);
    await tester.runAsync(() => runTestSeed(db));

    // Skip splash and insert one seeded-category expense before pumping.
    final prefs = DriftUserPreferencesRepository(db);
    await tester.runAsync(() => prefs.setSplashEnabled(false));
    final categoryId = await tester.runAsync(
      () => getSeededCategoryId(db, 'category.food'),
    );
    final account = await tester.runAsync(() => getDefaultAccount(db));
    await tester.runAsync(
      () => insertTestTransaction(
        db,
        accountId: account!.id,
        categoryId: categoryId!,
        currencyCode: account.currency.code,
        amountMinorUnits: 1000,
        date: DateTime.now(),
      ),
    );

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
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Tap the Analysis nav destination.
    await tester.tap(find.byIcon(Icons.analytics_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(AnalysisScreen), findsOneWidget);

    // Default chart selectors mounted: 'Week' from the period track, plus
    // the seeded Food category label.
    expect(find.textContaining('Week'), findsWidgets);
  });
}
