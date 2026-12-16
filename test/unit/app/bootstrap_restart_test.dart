// S2's automated half (cloud backup spec): drives the real bootstrapFor on
// a file database in a temp directory, with bootstrap()'s openDatabase
// steps. The captured scopes are never mounted, so this cannot prove that
// the interim frame disposes the old scope; S2's device check covers that.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/bootstrap.dart';
import 'package:ledgerly/app/providers/app_database_provider.dart';
import 'package:ledgerly/app/providers/app_restart_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/app/providers/theme_provider.dart';
import 'package:ledgerly/app/router.dart';
import 'package:ledgerly/data/database/app_database.dart';
import 'package:ledgerly/data/repositories/user_preferences_repository.dart';
import 'package:ledgerly/data/services/database_file_service.dart';

import '../../support/test_app.dart' show runTestSeed;
import '../repositories/_harness/test_app_database.dart';

@Dependencies([
  router,
  exchangeRateRepository,
  initialThemeMode,
  appDatabase,
  appRestart,
  userPreferencesRepository,
])
void main() {
  late Directory documents;
  late List<Widget> launched;
  AppDatabase? current;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  setUp(() {
    documents = Directory.systemTemp.createTempSync('bootstrap_restart');
    launched = [];
    current = null;
  });

  tearDown(() => documents.deleteSync(recursive: true));

  File file(String name) => File('${documents.path}/$name');

  @Dependencies([router, exchangeRateRepository])
  Future<void> bootstrap() => bootstrapFor(
    openDatabase: () async {
      // A restart must close the old database before the file swap. This
      // runs inside a pump, where only the unguarded expectSync may run.
      if (current case final old?) {
        expectSync(
          await old
              .customSelect('SELECT 1')
              .get()
              .then<Object?>((_) => null, onError: (Object e) => e),
          isStateError,
        );
      }
      await DatabaseFileService(documentsDirectory: () async => documents)
          .applyStagedRestore();
      return current = newFileTestAppDatabase(file('ledgerly.sqlite'));
    },
    localeService: const FixedLocaleService('en_US'),
    runAppFn: launched.add,
  );

  // A seeded database on the dark theme and JPY (the seed writes light and
  // USD), left where a restore stages it.
  Future<void> stage() async {
    final db = newFileTestAppDatabase(file('ledgerly.sqlite.restore'));
    await runTestSeed(db);
    final preferences = DriftUserPreferencesRepository(db);
    await preferences.setThemeMode(ThemeMode.dark);
    await preferences.setDefaultCurrency('JPY');
    await db.close();
  }

  // A container on the overrides of the scope launched at [index].
  ProviderContainer scope(int index) {
    final container = ProviderContainer(
      overrides: (launched[index] as ProviderScope).overrides,
    );
    addTearDown(container.dispose);
    return container;
  }

  testWidgets('opens a file staged before launch, with the old journal set '
      'aside', (tester) async {
    await tester.runAsync(stage);
    file('ledgerly.sqlite').writeAsBytesSync([1]);
    // A first byte of 0 marks the journal as not hot, so SQLite's reads
    // leave it in place; only the restore can move it.
    file('ledgerly.sqlite-journal').writeAsBytesSync([0]);

    await tester.runAsync(bootstrap);

    final container = scope(0);
    addTearDown(container.read(appDatabaseProvider).close);
    expect(container.read(initialThemeModeProvider), ThemeMode.dark);
    expect(file('ledgerly.sqlite-journal').existsSync(), isFalse);
  });

  group('appRestartProvider', () {
    // Calls [container]'s restart unawaited and pumps the interim widget it
    // launches. The restart then needs real time for its file and Drift I/O
    // and fake-time pumps for its microtasks, until the next scope launches.
    // openDatabase checks that the old database was closed by then.
    @Dependencies([appRestart])
    Future<void> restart(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      final count = launched.length;
      unawaited(container.read(appRestartProvider)());
      // Until the interim frame is drawn, the old database stays open.
      await tester.idle();
      await tester.runAsync(() => current!.customSelect('SELECT 1').get());
      await tester.pumpWidget(launched.last);
      for (var i = 0; i < 200 && launched.length < count + 2; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
    }

    testWidgets('relaunches on the staged database', (tester) async {
      await tester.runAsync(bootstrap);
      final old = scope(0);
      await tester.runAsync(stage);

      await restart(tester, old);

      expect(launched, [
        isA<ProviderScope>(),
        isA<SizedBox>(),
        isA<ProviderScope>(),
      ]);
      final next = scope(2);
      addTearDown(next.read(appDatabaseProvider).close);
      expect(next.read(initialThemeModeProvider), ThemeMode.dark);
      final preferences = next.read(userPreferencesRepositoryProvider);
      expect(await tester.runAsync(preferences.getThemeMode), ThemeMode.dark);
      expect(await tester.runAsync(preferences.getDefaultCurrency), 'JPY');
    });

    testWidgets('a second restart closes the database the first opened', (
      tester,
    ) async {
      await tester.runAsync(bootstrap);
      await restart(tester, scope(0));

      // openDatabase fails this unless the second database is closed.
      await restart(tester, scope(2));

      expect(launched, hasLength(5));
      addTearDown(scope(4).read(appDatabaseProvider).close);
    });
  });
}
