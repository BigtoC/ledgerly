// M4 §7.8 — Bootstrap ordering proof (PRD risk #8: locale at the wrong time).
//
// Uses the `@visibleForTesting bootstrapFor(...)` entry point with spy
// callbacks to assert the ordering constraints the PRD mandates:
//   - DB opens before seed runs.
//   - DB opens before `runApp` is called.
//   - `runApp` is called exactly once.
//   - `runApp` receives a `ProviderScope` wrapping `App`.

import 'dart:io' show File;

import 'package:drift/native.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/app.dart';
import 'package:ledgerly/app/bootstrap.dart';
import 'package:ledgerly/app/providers/app_restart_provider.dart';
import 'package:ledgerly/app/providers/default_currency_provider.dart';
import 'package:ledgerly/app/providers/locale_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/app/providers/theme_provider.dart';
import 'package:ledgerly/app/router.dart';
import 'package:ledgerly/data/database/app_database.dart';
import 'package:ledgerly/domain/use_cases/recurring_generation_use_case.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_controller.dart';

import '../../support/test_app.dart' show FixedLocaleService, noRestoreFiles;

@Dependencies([
  initialDefaultCurrency,
  router,
  themeMode,
  userLocalePreference,
  exchangeRateRepository,
  appRestart,
  BackupController,
])
void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  tearDownAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
  });

  group('bootstrapFor ordering', () {
    test('runApp receives a ProviderScope', () async {
      Widget? launched;

      await bootstrapFor(
        files: noRestoreFiles,
        openDatabase: () async => AppDatabase(NativeDatabase.memory()),
        localeService: const FixedLocaleService('en_US'),
        runAppFn: (w) => launched = w,
      );

      expect(launched, isA<ProviderScope>());
    });

    test('root ProviderScope disables Riverpod 3 automatic retry', () async {
      Widget? launched;

      await bootstrapFor(
        files: noRestoreFiles,
        openDatabase: () async => AppDatabase(NativeDatabase.memory()),
        localeService: const FixedLocaleService('en_US'),
        runAppFn: (w) => launched = w,
      );

      final retry = (launched! as ProviderScope).retry;
      expect(retry, isNotNull);
      expect(retry!(0, Exception('network down')), isNull);
    });

    test('root ProviderScope overrides appRestartProvider', () async {
      Widget? launched;
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await bootstrapFor(
        files: noRestoreFiles,
        openDatabase: () async => db,
        localeService: const FixedLocaleService('en_US'),
        runAppFn: (w) => launched = w,
      );

      final container = ProviderContainer(
        overrides: (launched! as ProviderScope).overrides,
      );
      addTearDown(container.dispose);
      expect(() => container.read(appRestartProvider), returnsNormally);
    });

    test(
      'initialize formatting, eager reads, and seed happen before runApp',
      () async {
        final log = <String>[];
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await bootstrapFor(
          files: noRestoreFiles,
          openDatabase: () async {
            log.add('openDatabase');
            return db;
          },
          localeService: const FixedLocaleService('en_US'),
          initializeDateFormattingFn: (locale) async {
            log.add('initializeDateFormatting:$locale');
          },
          getSplashEnabledFn: (_) async {
            log.add('getSplashEnabled');
            return true;
          },
          getSplashStartDateFn: (_) async {
            log.add('getSplashStartDate');
            return null;
          },
          runFirstRunSeedFn:
              ({
                required db,
                required currencies,
                required categories,
                required accountTypes,
                required accounts,
                required preferences,
                required localeService,
              }) async {
                log.add('runFirstRunSeed');
              },
          runAppFn: (_) => log.add('runApp'),
        );

        expect(
          log,
          containsAllInOrder([
            'openDatabase',
            'initializeDateFormatting:en_US',
            'initializeDateFormatting:zh_TW',
            'initializeDateFormatting:zh_CN',
            'getSplashEnabled',
            'getSplashStartDate',
            'runFirstRunSeed',
            'runApp',
          ]),
        );
      },
    );

    test(
      'first frame uses the seeded default currency after first-run seed',
      () async {
        Widget? launched;
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await bootstrapFor(
          files: noRestoreFiles,
          openDatabase: () async => db,
          localeService: const FixedLocaleService('en_US'),
          runFirstRunSeedFn:
              ({
                required db,
                required currencies,
                required categories,
                required accountTypes,
                required accounts,
                required preferences,
                required localeService,
              }) async {
                await preferences.setDefaultCurrency('JPY');
              },
          runAppFn: (widget) => launched = widget,
        );

        final scope = launched as ProviderScope;
        final container = ProviderContainer(overrides: scope.overrides);
        addTearDown(container.dispose);

        expect(container.read(initialDefaultCurrencyProvider), 'JPY');
      },
    );

    testWidgets('recurring generation is deferred until after runApp', (
      tester,
    ) async {
      final log = <String>[];
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      Widget? launched;

      await tester.runAsync(() async {
        await bootstrapFor(
          files: noRestoreFiles,
          openDatabase: () async => db,
          localeService: const FixedLocaleService('en_US'),
          runRecurringGenerationFn: (_) async {
            log.add('runRecurringGeneration');
            return const RecurringGenerationResult(outcomes: []);
          },
          runAppFn: (widget) {
            log.add('runApp');
            launched = widget;
          },
        );
      });

      expect(log, ['runApp']);
      expect(launched, isNotNull);

      final app = ((launched as ProviderScope).child as App);
      app.onFirstFrame!.call();
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });

      expect(log, ['runApp', 'runRecurringGeneration']);
    });

    test('main.dart has only one await (G9 guardrail)', () {
      // Static assertion — reads lib/main.dart and checks that the sole
      // awaited line is `bootstrap()`. Does not execute main().
      final mainSource = File('lib/main.dart').readAsStringSync();
      final awaitLines = mainSource
          .split('\n')
          .where((l) => RegExp(r'^\s*await\b').hasMatch(l))
          .toList();
      expect(
        awaitLines,
        hasLength(1),
        reason: 'lib/main.dart must contain exactly one await (bootstrap())',
      );
      expect(awaitLines.first, contains('bootstrap()'));
    });

    test('bootstrap() opens the database its file service swaps', () {
      // Static assertion, like G9: bootstrap() reaches path_provider and the
      // real driftDatabase, so tests pass their own files and openDatabase.
      final source = File('lib/app/bootstrap.dart').readAsStringSync();
      expect(
        source,
        matches(RegExp(r'files: files,[^;]*databasePath: files\.databasePath')),
      );
    });

    test('a startup failure with no restore rethrows', () async {
      Widget? launched;

      final call = bootstrapFor(
        files: noRestoreFiles,
        openDatabase: () async => AppDatabase(NativeDatabase.memory()),
        localeService: const FixedLocaleService('en_US'),
        getSplashEnabledFn: (_) => throw StateError('startup fails'),
        runAppFn: (w) => launched = w,
      );

      await expectLater(call, throwsStateError);
      expect(launched, isNull);
    });
  });
}
