// Pins App's one-off "restore failed" message (#168): bootstrap relaunches
// on the old database after a restore fails at startup, and the message
// must show on whichever screen opens first, splash or Home.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/app.dart';
import 'package:ledgerly/app/providers/locale_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/app/providers/splash_redirect_provider.dart';
import 'package:ledgerly/app/providers/theme_provider.dart';
import 'package:ledgerly/app/router.dart';
import 'package:ledgerly/data/database/app_database.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_controller.dart';

import '../../support/test_app.dart';

const _message = 'Restore failed. Your previous data was kept.';

@Dependencies([
  router,
  themeMode,
  userLocalePreference,
  exchangeRateRepository,
  BackupController,
])
void main() {
  late AppDatabase db;

  setUp(() async {
    db = newTestAppDatabase();
    addTearDown(db.close);
    await runTestSeed(db);
  });

  /// Pumps [app] past its first frame, with the splash screen [splash].
  @Dependencies([
    router,
    themeMode,
    userLocalePreference,
    exchangeRateRepository,
    BackupController,
  ])
  Future<void> pumpApp(
    WidgetTester tester,
    App app, {
    required bool splash,
  }) async {
    final container = makeTestContainer(
      db: db,
      extraOverrides: [
        splashGateSnapshotProvider.overrideWithValue(
          SplashGateSnapshot.withInitial(
            enabled: splash,
            startDate: DateTime(2026),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: app),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows the message over Home', (tester) async {
    await pumpApp(tester, const App(restoreFailed: true), splash: false);

    expect(find.widgetWithText(SnackBar, _message), findsOneWidget);
  });

  testWidgets('shows the message over the splash screen', (tester) async {
    await pumpApp(tester, const App(restoreFailed: true), splash: true);

    expect(find.widgetWithText(SnackBar, _message), findsOneWidget);
  });

  testWidgets('shows no message after a normal start', (tester) async {
    await pumpApp(tester, const App(), splash: false);

    expect(find.byType(SnackBar), findsNothing);
  });
}
