// S2's automated half (cloud backup spec) and #168's rollback: drives the
// real bootstrapFor on a file database in a temp directory. The captured
// scopes are never mounted, so this cannot prove that the interim frame
// disposes the old scope; S2's device check covers that.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/app.dart';
import 'package:ledgerly/app/bootstrap.dart';
import 'package:ledgerly/app/providers/app_database_provider.dart';
import 'package:ledgerly/app/providers/app_restart_provider.dart';
import 'package:ledgerly/app/providers/default_currency_provider.dart';
import 'package:ledgerly/app/providers/locale_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/app/providers/theme_provider.dart';
import 'package:ledgerly/app/router.dart';
import 'package:ledgerly/data/database/app_database.dart';
import 'package:ledgerly/data/repositories/user_preferences_repository.dart';
import 'package:ledgerly/data/services/database_file_service.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_controller.dart';

import '../../support/test_app.dart' show runTestSeed;
import '../repositories/_harness/test_app_database.dart';

Future<bool> _readSplashEnabled(UserPreferencesRepository preferences) =>
    preferences.getSplashEnabled();

@Dependencies([
  router,
  exchangeRateRepository,
  initialThemeMode,
  initialDefaultCurrency,
  themeMode,
  userLocalePreference,
  BackupController,
  appDatabase,
  appRestart,
  userPreferencesRepository,
])
void main() {
  late Directory documents;
  late List<Widget> launched;
  // Whether ledgerly.sqlite.old existed as each widget launched.
  late List<bool> oldAtLaunch;
  AppDatabase? current;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  setUp(() {
    documents = Directory.systemTemp.createTempSync('bootstrap_restart');
    launched = [];
    oldAtLaunch = [];
    current = null;
  });

  tearDown(() => documents.deleteSync(recursive: true));

  File file(String name) => File('${documents.path}/$name');

  // bootstrap()'s steps on the temp directory. [getSplashEnabledFn] can
  // make step 5 fail.
  @Dependencies([router, exchangeRateRepository])
  Future<void> bootstrap({
    ReadSplashEnabledFn getSplashEnabledFn = _readSplashEnabled,
  }) => bootstrapFor(
    files: DatabaseFileService(documentsDirectory: () async => documents),
    openDatabase: () async {
      // A restart or a rollback must close the database it replaces before
      // the file swap. This runs inside a pump, where only the unguarded
      // expectSync may run.
      if (current case final old?) {
        expectSync(
          await old
              .customSelect('SELECT 1')
              .get()
              .then<Object?>((_) => null, onError: (Object e) => e),
          isStateError,
        );
      }
      return current = newFileTestAppDatabase(file('ledgerly.sqlite'));
    },
    localeService: const FixedLocaleService('en_US'),
    getSplashEnabledFn: getSplashEnabledFn,
    runAppFn: (widget) {
      oldAtLaunch.add(file('ledgerly.sqlite.old').existsSync());
      launched.add(widget);
    },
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

  // The database a restore replaces: seeded, then switched to EUR.
  Future<void> seedOld() async {
    final db = newFileTestAppDatabase(file('ledgerly.sqlite'));
    await runTestSeed(db);
    await DriftUserPreferencesRepository(db).setDefaultCurrency('EUR');
    await db.close();
  }

  // A staged file that is not a database, so startup fails after the swap.
  void stageDamaged() =>
      file('ledgerly.sqlite.restore').writeAsBytesSync(List.filled(4096, 7));

  // No file a swap or rollback works with is left beside the database.
  void expectOnlyTheDatabase() {
    for (final name in [
      'ledgerly.sqlite.old',
      'ledgerly.sqlite.old-journal',
      'ledgerly.sqlite.restore',
    ]) {
      expect(file(name).existsSync(), isFalse, reason: name);
    }
  }

  // The App launched at [index].
  @Dependencies([
    router,
    themeMode,
    userLocalePreference,
    exchangeRateRepository,
    BackupController,
  ])
  App app(int index) => (launched[index] as ProviderScope).child as App;

  // A container on the overrides of the scope launched at [index].
  ProviderContainer scope(int index) {
    final container = ProviderContainer(
      overrides: (launched[index] as ProviderScope).overrides,
    );
    addTearDown(container.dispose);
    return container;
  }

  testWidgets('opens a file staged before launch and deletes the old file '
      'and its journal once it starts', (tester) async {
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
    expect(app(0).restoreFailed, isFalse);
    expectOnlyTheDatabase();
    // Confirmed before the app could write to the restored file.
    expect(oldAtLaunch, [false]);
  });

  testWidgets('a restore that fails at startup puts the old database back '
      'and says so', (tester) async {
    await tester.runAsync(seedOld);
    stageDamaged();

    await tester.runAsync(bootstrap);

    expect(launched, hasLength(1));
    expect(app(0).restoreFailed, isTrue);
    final container = scope(0);
    addTearDown(container.read(appDatabaseProvider).close);
    expect(container.read(initialDefaultCurrencyProvider), 'EUR');
    expectOnlyTheDatabase();
  });

  testWidgets('a leftover .old beside a database that starts is deleted', (
    tester,
  ) async {
    await tester.runAsync(seedOld);
    file('ledgerly.sqlite.old').writeAsBytesSync([1]);
    file('ledgerly.sqlite.old-journal').writeAsBytesSync([3]);

    await tester.runAsync(bootstrap);

    addTearDown(scope(0).read(appDatabaseProvider).close);
    expect(app(0).restoreFailed, isFalse);
    expectOnlyTheDatabase();
  });

  testWidgets('when the old database fails too, rethrows without rolling '
      'back again', (tester) async {
    await tester.runAsync(seedOld);
    stageDamaged();

    final error = await tester.runAsync(
      () => bootstrap(
        getSplashEnabledFn: (_) => throw StateError('old database fails'),
      ).then<Object?>((_) => null, onError: (Object e) => e),
    );

    expect(error, isStateError);
    expect(launched, isEmpty);
    expectOnlyTheDatabase();
    final old = newFileTestAppDatabase(file('ledgerly.sqlite'));
    addTearDown(old.close);
    final preferences = DriftUserPreferencesRepository(old);
    expect(await tester.runAsync(preferences.getDefaultCurrency), 'EUR');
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
      expectOnlyTheDatabase();
    });

    testWidgets('a restart onto a restore that fails relaunches on the old '
        'database and says so', (tester) async {
      await tester.runAsync(seedOld);
      await tester.runAsync(bootstrap);
      final old = scope(0);
      stageDamaged();

      await restart(tester, old);

      expect(launched, [
        isA<ProviderScope>(),
        isA<SizedBox>(),
        isA<ProviderScope>(),
      ]);
      expect(app(2).restoreFailed, isTrue);
      final next = scope(2);
      addTearDown(next.read(appDatabaseProvider).close);
      expect(next.read(initialDefaultCurrencyProvider), 'EUR');
      expectOnlyTheDatabase();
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
