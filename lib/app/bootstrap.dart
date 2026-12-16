import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import '../data/database/app_database.dart';
import '../data/repositories/account_repository.dart';
import '../data/repositories/account_type_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/currency_repository.dart';
import '../data/repositories/pending_transaction_repository.dart';
import '../data/repositories/recurring_rules_repository.dart';
import '../data/repositories/transaction_repository.dart';
import '../data/repositories/user_preferences_repository.dart';
import '../data/seed/first_run_seed.dart';
import '../data/services/database_file_service.dart';
import '../data/services/locale_service.dart';
import '../domain/use_cases/recurring_generation_use_case.dart';
import 'app.dart';
import 'providers/app_database_provider.dart';
import 'providers/app_restart_provider.dart';
import 'providers/default_currency_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/repository_providers.dart';
import 'providers/splash_redirect_provider.dart';
import 'providers/theme_provider.dart';
import 'router.dart';

typedef InitializeDateFormattingFn = Future<void> Function(String locale);
typedef ReadSplashEnabledFn = Future<bool> Function(
  UserPreferencesRepository preferences,
);
typedef ReadSplashStartDateFn = Future<DateTime?> Function(
  UserPreferencesRepository preferences,
);
typedef RunFirstRunSeedFn = Future<void> Function({
  required AppDatabase db,
  required CurrencyRepository currencies,
  required CategoryRepository categories,
  required AccountTypeRepository accountTypes,
  required AccountRepository accounts,
  required UserPreferencesRepository preferences,
  required LocaleService localeService,
});
typedef RunRecurringGenerationFn = Future<RecurringGenerationResult> Function(
  AppDatabase db,
);

/// Retry policy for every provider in the app: never retry.
///
/// Riverpod 3 retries failing providers by default (exponential backoff,
/// up to 10 attempts) and reports them as loading while it does. Ledgerly
/// relies on errors surfacing immediately, as they did on Riverpod 2: the
/// screens render their error states, and callers awaiting `.future` fail
/// fast instead of waiting through the backoff. The root `ProviderScope`
/// in [bootstrap] and the shared test harness (`test/support/test_app.dart`)
/// pass this as `retry:`; containers built directly in tests keep
/// Riverpod's default retry.
Duration? noProviderRetry(int retryCount, Object error) => null;

Future<bool> _readSplashEnabled(UserPreferencesRepository preferences) =>
    preferences.getSplashEnabled();

Future<DateTime?> _readSplashStartDate(UserPreferencesRepository preferences) =>
    preferences.getSplashStartDate();

Future<RecurringGenerationResult> _runRecurringGeneration(AppDatabase db) {
  final useCase = RecurringGenerationUseCase(
    recurringRepo: DriftRecurringRulesRepository(db),
    pendingRepo: DriftPendingTransactionRepository(
      db,
      txRepo: DriftTransactionRepository(db),
    ),
    db: db,
  );
  return useCase.execute();
}

@Dependencies([router, exchangeRateRepository])
Future<void> bootstrap() {
  const files = DatabaseFileService();
  return bootstrapFor(
    files: files,
    openDatabase: () async => AppDatabase(
      driftDatabase(
        name: 'ledgerly',
        native: DriftNativeOptions(databasePath: files.databasePath),
      ),
    ),
    localeService: const LocaleService(),
  );
}

@visibleForTesting
@Dependencies([router, exchangeRateRepository])
Future<void> bootstrapFor({
  required DatabaseFileService files,
  required Future<AppDatabase> Function() openDatabase,
  required LocaleService localeService,
  void Function(Widget)? runAppFn,
  InitializeDateFormattingFn initializeDateFormattingFn =
      initializeDateFormatting,
  ReadSplashEnabledFn getSplashEnabledFn = _readSplashEnabled,
  ReadSplashStartDateFn getSplashStartDateFn = _readSplashStartDate,
  RunFirstRunSeedFn runFirstRunSeedFn = runFirstRunSeed,
  RunRecurringGenerationFn runRecurringGenerationFn = _runRecurringGeneration,
}) async {
  // Step 1 — Framework binding.
  WidgetsFlutterBinding.ensureInitialized();
  final launch = runAppFn ?? runApp;

  // Steps 2–7, run again by the in-process restart that finishes a restore
  // and by the rollback of a restore that fails here. [restoreFailed]
  // tells the relaunched App to say so.
  @Dependencies([router, exchangeRateRepository])
  Future<void> start({bool restoreFailed = false}) async {
    AppDatabase? opened;
    try {
      // Step 2 — Swap in a staged restore, keeping the old file as .old,
      // then open AppDatabase (runs migrations).
      await files.applyStagedRestore();
      final db = opened = await openDatabase();

      // Step 3 — LocaleService (synchronous; dedicated step for PRD ordering).

      // Step 4 — intl locale data (must precede first DateFormat call).
      await initializeDateFormattingFn('en_US');
      await initializeDateFormattingFn('zh_TW');
      await initializeDateFormattingFn('zh_CN');

      // Step 5 — Eager preference read. Pre-seeds the first frame so the
      // router, splash UI, theme, and locale all see persisted values
      // immediately. BackupRepository.stageRestore reads the same
      // preferences (and step 6's) from a backup before staging it, so a
      // bad backup usually fails on the Backup screen, before the rollback
      // below is needed.
      final preferencesRepo = DriftUserPreferencesRepository(db);
      final initialThemeMode = await preferencesRepo.getThemeMode();
      final initialLocale = await preferencesRepo.getLocale();
      final splashEnabled = await getSplashEnabledFn(preferencesRepo);
      final splashStartDate = await getSplashStartDateFn(preferencesRepo);

      // Step 6 — First-run seed (idempotent; short-circuits if already run).
      final currenciesRepo = DriftCurrencyRepository(db);
      await runFirstRunSeedFn(
        db: db,
        currencies: currenciesRepo,
        categories: DriftCategoryRepository(db),
        accountTypes: DriftAccountTypeRepository(db, currenciesRepo),
        accounts: DriftAccountRepository(db, currenciesRepo),
        preferences: preferencesRepo,
        localeService: localeService,
      );
      final initialDefaultCurrency = await preferencesRepo.getDefaultCurrency();

      // The restored file, if any, got through every step: confirm it.
      await files.deleteOldDatabase();

      // Step 7 — ProviderScope with DB override + pre-seeded splash gate.
      // Recurring generation is scheduled from the App's first-frame callback
      // so startup is not blocked by due-rule processing.
      launch(
        ProviderScope(
          retry: noProviderRetry,
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            initialThemeModeProvider.overrideWithValue(initialThemeMode),
            initialPreferredLocaleProvider.overrideWithValue(initialLocale),
            initialDefaultCurrencyProvider.overrideWithValue(
              initialDefaultCurrency,
            ),
            splashGateSnapshotProvider.overrideWith(
              (ref) => SplashGateSnapshot.withInitial(
                enabled: splashEnabled,
                startDate: splashStartDate,
              ).bindTo(ref, preferencesRepo),
            ),
            // One interim frame unmounts the old scope, which disposes its
            // container, before this database closes; see bootstrap.md.
            appRestartProvider.overrideWithValue(() async {
              launch(const SizedBox.shrink());
              await WidgetsBinding.instance.endOfFrame;
              await db.close();
              await start();
            }),
          ],
          child: App(
            restoreFailed: restoreFailed,
            onFirstFrame: () {
              unawaited(() async {
                try {
                  await runRecurringGenerationFn(db);
                } on Object {
                  // Generation failures must not crash or block startup.
                }
              }());
            },
          ),
        ),
      );
    } on Object {
      // A restored file failed here: put the old database back and start
      // again on it. With no .old (no restore, or the old database failing
      // after a rollback put it back) the error stands.
      await opened?.close();
      if (!await files.rollBackRestore()) rethrow;
      await start(restoreFailed: true);
    }
  }

  await start();
}
