// SettingsScreen widget tests (plan §3.3).
//
// Covers:
//   - Data state renders all sections (Appearance, General, Data
//     Management, Splash)
//     with their labels localized via AppLocalizations.
//   - Theme segmented control exercises the `setThemeMode` command.
//   - ManageAccountsTile shows "Add an account" when there are no active accounts.
//   - ManageAccountsTile shows account name when there is 1 active account.
//   - ManageAccountsTile uses the accounts slice default for multi-account subtitles.
//   - ManageAccountsTile falls back to the first active account when the default is absent.
//   - "Manage Categories" tile navigates to `/settings/categories`.
//   - "Import from CSV" and "Export data" tiles sit in the Data
//     Management section and navigate to `/settings/import` and
//     `/settings/export`.
//   - "Google Drive backup" tile sits in Data Management between Export
//     data and Pending transactions, navigates to `/settings/backup`, and
//     shows an overdue subtitle only while automatic backup is on and
//     this device's last backup is at least twice the period old, or
//     missing (D-26).
//   - "Pending transactions" tile sits in Data Management, navigates to
//     `/settings/pending`, and shows and announces its red dot only while
//     a pending row is visible (not for the row inside the skip-undo
//     window).
//   - Locale change via `setLocale` writes through the repo; a manual
//     MaterialApp locale swap then verifies visible strings change
//     without re-navigating.
//   - 2× text scale survives.
//   - "new version" badge appears beside the app version only when an
//     update URL is available, and survives 2× text scale.
//   - The footer shows the installed version and build number.
//   - A failed theme, language or default-currency write shows
//     `errorSnackbarGeneric` instead of escaping as an uncaught error.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import 'package:ledgerly/app/bootstrap.dart';
import 'package:ledgerly/app/providers/app_update_provider.dart';
import 'package:ledgerly/app/providers/app_version_provider.dart';
import 'package:ledgerly/app/providers/default_currency_provider.dart';
import 'package:ledgerly/app/providers/exchange_rates_provider.dart';
import 'package:ledgerly/app/providers/repository_providers.dart';
import 'package:ledgerly/domain/models/account.dart';
import 'package:ledgerly/domain/models/app_update.dart';
import 'package:ledgerly/domain/models/currency.dart';
import 'package:ledgerly/domain/models/drive_backup.dart';
import 'package:ledgerly/domain/models/pending_transaction.dart';
import 'package:ledgerly/data/repositories/account_repository.dart';
import 'package:ledgerly/data/repositories/currency_repository.dart';
import 'package:ledgerly/data/repositories/user_preferences_repository.dart';
import 'package:ledgerly/ui/features/accounts/view_models/accounts_controller.dart';
import 'package:ledgerly/ui/features/accounts/view_models/accounts_state.dart';
import 'package:ledgerly/ui/features/home/view_models/pending_controller.dart';
import 'package:ledgerly/ui/features/home/view_models/pending_state.dart';
import 'package:ledgerly/ui/features/settings/backup/view_models/backup_providers.dart';
import 'package:ledgerly/ui/features/settings/view_models/settings_controller.dart';
import 'package:ledgerly/ui/features/settings/views/settings_screen.dart';
import 'package:ledgerly/ui/features/settings/views/new_version_badge.dart';
import 'package:ledgerly/ui/features/settings/views/settings_section.dart';
import 'package:ledgerly/ui/features/settings/view_models/settings_state.dart';
import 'package:ledgerly/core/l10n/app_localizations_delegates.dart';
import 'package:ledgerly/l10n/app_localizations.dart';

import '../../../support/text_scale.dart';

class _MockUserPreferencesRepository extends Mock
    implements UserPreferencesRepository {}

class _MockAccountRepository extends Mock implements AccountRepository {}

class _MockCurrencyRepository extends Mock implements CurrencyRepository {}

class _FakeSettingsController(final SettingsState _fixed)
    extends SettingsController {
  @override
  Stream<SettingsState> build() async* {
    yield _fixed;
  }
}

class _FakeAccountsController(final AccountsState _fixed)
    extends AccountsController {
  @override
  Stream<AccountsState> build() async* {
    yield _fixed;
  }
}

class _FakePendingController(final PendingState _fixed)
    extends PendingController {
  @override
  Stream<PendingState> build() async* {
    yield _fixed;
  }
}

const _usd = Currency(code: 'USD', decimals: 2, symbol: r'$');
const _jpy = Currency(code: 'JPY', decimals: 0, symbol: '¥');

final _genericError = lookupAppLocalizations(const Locale('en'))
    .errorSnackbarGeneric;

Account _a({required int id, required String name}) =>
    Account(id: id, name: name, accountTypeId: 1, currency: _usd);

class _StubRouter {
  static GoRouter build(Widget home) {
    return GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => home),
        GoRoute(
          path: '/settings/manage-accounts/new',
          builder: (_, _) => const Scaffold(body: Text('ADD_ACCOUNT')),
        ),
        GoRoute(
          path: '/settings/categories',
          builder: (_, _) => const Scaffold(body: Text('MANAGE_CATEGORIES')),
        ),
        GoRoute(
          path: '/settings/import',
          builder: (_, _) => const Scaffold(body: Text('CSV_IMPORT')),
        ),
        GoRoute(
          path: '/settings/export',
          builder: (_, _) => const Scaffold(body: Text('CSV_EXPORT')),
        ),
        GoRoute(
          path: '/settings/backup',
          builder: (_, _) => const Scaffold(body: Text('BACKUP')),
        ),
        GoRoute(
          path: '/settings/pending',
          builder: (_, _) => const Scaffold(body: Text('PENDING_TRANSACTIONS')),
        ),
      ],
    );
  }
}

@Dependencies([
  SettingsController,
  AccountsController,
  exchangeRates,
  initialDefaultCurrency,
  defaultCurrency,
  PendingController,
  backupFrequency,
  backupLastBackupAt,
])
Widget _wrap({
  required ProviderContainer container,
  double textScale = 1.0,
  Locale? locale,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: textScaleBuilder(textScale),
      routerConfig: _StubRouter.build(const SettingsScreen()),
    ),
  );
}

ProviderContainer _makeContainer({
  required UserPreferencesRepository prefs,
  required AccountRepository accountRepo,
  required CurrencyRepository currencyRepo,
  required SettingsState fixed,
  AccountsState? accountsFixed,
  AppUpdate? update,
  ({String version, String buildNumber})? appVersion,
  PendingState pending = const PendingState.empty(),
  Stream<BackupFrequency>? backupFrequency,
  Stream<DateTime?>? lastBackupAt,
}) {
  final defaultAccountsState =
      accountsFixed ??
      const AccountsState.data(
        active: [],
        archived: [],
        defaultAccountId: null,
      );
  // The backup tile's overdue subtitle watches both.
  when(() => prefs.watchBackupFrequency())
      .thenAnswer((_) => backupFrequency ?? Stream.value(BackupFrequency.off));
  when(() => prefs.watchLastBackupAt())
      .thenAnswer((_) => lastBackupAt ?? Stream.value(null));
  return ProviderContainer(
    retry: noProviderRetry,
    overrides: [
      userPreferencesRepositoryProvider.overrideWithValue(prefs),
      accountRepositoryProvider.overrideWithValue(accountRepo),
      currencyRepositoryProvider.overrideWithValue(currencyRepo),
      settingsControllerProvider.overrideWith(
        () => _FakeSettingsController(fixed),
      ),
      accountsControllerProvider.overrideWith(
        () => _FakeAccountsController(defaultAccountsState),
      ),
      availableAppUpdateProvider.overrideWithBuild((ref, notifier) => update),
      pendingControllerProvider.overrideWith(
        () => _FakePendingController(pending),
      ),
      if (appVersion != null)
        appVersionProvider.overrideWith((ref) async => appVersion),
    ],
  );
}

final _update = AppUpdate(
  version: 'v0.7.2',
  fileName: 'ledgerly-v0.7.2-arm64-v8a.apk',
  apkUrl: Uri.parse('https://example.com/ledgerly-v0.7.2-arm64-v8a.apk'),
);

const _badgeKey = ValueKey('settingsNewVersionBadge');

SettingsData _data() => const SettingsData(
  themeMode: ThemeMode.light,
  locale: null,
  defaultCurrency: 'USD',
  splashEnabled: true,
  splashStartDate: null,
  splashDisplayText: null,
  splashButtonLabel: null,
);

@Dependencies([
  SettingsController,
  AccountsController,
  exchangeRates,
  initialDefaultCurrency,
  defaultCurrency,
  PendingController,
  backupFrequency,
  backupLastBackupAt,
])
void main() {
  setUpAll(() {
    registerFallbackValue(ThemeMode.light);
  });

  testWidgets('SS01: all section headers render on data', (tester) async {
    final prefs = _MockUserPreferencesRepository();
    final accountRepo = _MockAccountRepository();
    final currencyRepo = _MockCurrencyRepository();
    final container = _makeContainer(
      prefs: prefs,
      accountRepo: accountRepo,
      currencyRepo: currencyRepo,
      fixed: _data(),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();

    // Section headers may be offscreen on the default test viewport;
    // `find.text` matches the element even if it has not laid out yet,
    // which is what we want here — the widget tree exists regardless of
    // scroll position.
    expect(find.text('Appearance', skipOffstage: false), findsOneWidget);
    expect(find.text('General', skipOffstage: false), findsOneWidget);
    expect(find.text('Data Management', skipOffstage: false), findsOneWidget);
    expect(find.text('Splash screen', skipOffstage: false), findsOneWidget);
  });

  testWidgets(
    'SS02: ManageAccountsTile shows "Add an account" when there are no active accounts',
    (tester) async {
      final prefs = _MockUserPreferencesRepository();
      final accountRepo = _MockAccountRepository();
      final currencyRepo = _MockCurrencyRepository();

      final container = _makeContainer(
        prefs: prefs,
        accountRepo: accountRepo,
        currencyRepo: currencyRepo,
        fixed: _data(),
        accountsFixed: const AccountsState.data(
          active: [],
          archived: [],
          defaultAccountId: null,
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      // Scroll the ManageAccountsTile into view before asserting.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settingsManageAccountsTile')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Add an account', skipOffstage: false), findsOneWidget);
    },
  );

  testWidgets(
    'SS03: ManageAccountsTile shows account name when there is 1 active account',
    (tester) async {
      final prefs = _MockUserPreferencesRepository();
      final accountRepo = _MockAccountRepository();
      final currencyRepo = _MockCurrencyRepository();

      final container = _makeContainer(
        prefs: prefs,
        accountRepo: accountRepo,
        currencyRepo: currencyRepo,
        fixed: _data(),
        accountsFixed: AccountsState.data(
          active: [
            AccountWithBalance(
              account: _a(id: 7, name: 'Main Cash'),
              balancesByCurrency: const {},
              affordance: AccountRowAffordance.archive,
            ),
          ],
          archived: const [],
          defaultAccountId: 7,
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      // Scroll the ManageAccountsTile into view before asserting.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settingsManageAccountsTile')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // The tile subtitle shows the account name.
      expect(find.text('Main Cash', skipOffstage: false), findsOneWidget);
    },
  );

  testWidgets(
    'SS03b: ManageAccountsTile uses AccountsData.defaultAccountId for multi-account subtitle',
    (tester) async {
      final prefs = _MockUserPreferencesRepository();
      final accountRepo = _MockAccountRepository();
      final currencyRepo = _MockCurrencyRepository();

      final container = _makeContainer(
        prefs: prefs,
        accountRepo: accountRepo,
        currencyRepo: currencyRepo,
        fixed: _data(),
        accountsFixed: AccountsState.data(
          active: [
            AccountWithBalance(
              account: _a(id: 1, name: 'Cash'),
              balancesByCurrency: const {},
              affordance: AccountRowAffordance.archive,
            ),
            AccountWithBalance(
              account: _a(id: 2, name: 'Savings'),
              balancesByCurrency: const {},
              affordance: AccountRowAffordance.archive,
            ),
          ],
          archived: const [],
          defaultAccountId: 2,
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settingsManageAccountsTile')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Savings +1 more', skipOffstage: false), findsOneWidget);
    },
  );

  testWidgets(
    'SS03c: ManageAccountsTile falls back to the first active account when default is missing',
    (tester) async {
      final prefs = _MockUserPreferencesRepository();
      final accountRepo = _MockAccountRepository();
      final currencyRepo = _MockCurrencyRepository();

      final container = _makeContainer(
        prefs: prefs,
        accountRepo: accountRepo,
        currencyRepo: currencyRepo,
        fixed: _data(),
        accountsFixed: AccountsState.data(
          active: [
            AccountWithBalance(
              account: _a(id: 1, name: 'Cash'),
              balancesByCurrency: const {},
              affordance: AccountRowAffordance.archive,
            ),
            AccountWithBalance(
              account: _a(id: 2, name: 'Savings'),
              balancesByCurrency: const {},
              affordance: AccountRowAffordance.archive,
            ),
          ],
          archived: const [],
          defaultAccountId: 99,
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settingsManageAccountsTile')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Cash +1 more', skipOffstage: false), findsOneWidget);
    },
  );

  testWidgets('SS04: theme segmented control writes via setThemeMode', (
    tester,
  ) async {
    final prefs = _MockUserPreferencesRepository();
    final accountRepo = _MockAccountRepository();
    final currencyRepo = _MockCurrencyRepository();
    when(() => prefs.setThemeMode(ThemeMode.dark)).thenAnswer((_) async {});

    final container = _makeContainer(
      prefs: prefs,
      accountRepo: accountRepo,
      currencyRepo: currencyRepo,
      fixed: _data(),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    verify(() => prefs.setThemeMode(ThemeMode.dark)).called(1);
  });

  testWidgets(
    'SS05: Manage Categories tile navigates to /settings/categories',
    (tester) async {
      final prefs = _MockUserPreferencesRepository();
      final accountRepo = _MockAccountRepository();
      final currencyRepo = _MockCurrencyRepository();

      final container = _makeContainer(
        prefs: prefs,
        accountRepo: accountRepo,
        currencyRepo: currencyRepo,
        fixed: _data(),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      // Scroll the CustomScrollView until the tile is visible, then tap.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settingsManageCategoriesTile')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(
        find.byKey(const ValueKey('settingsManageCategoriesTile')),
      );
      await tester.pumpAndSettle();

      expect(find.text('MANAGE_CATEGORIES'), findsOneWidget);
    },
  );

  testWidgets('SS05b: Import from CSV tile navigates to /settings/import', (
    tester,
  ) async {
    final container = _makeContainer(
      prefs: _MockUserPreferencesRepository(),
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();

    const tile = ValueKey('settingsImportCsvTile');
    await tester.scrollUntilVisible(
      find.byKey(tile),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(tile));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(tile),
        matching: find.text('Import from CSV'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _dataManagementSection(), matching: find.byKey(tile)),
      findsOneWidget,
    );
    await tester.tap(find.byKey(tile));
    await tester.pumpAndSettle();

    expect(find.text('CSV_IMPORT'), findsOneWidget);
  });

  testWidgets('SS05c: Export data tile navigates to /settings/export', (
    tester,
  ) async {
    final container = _makeContainer(
      prefs: _MockUserPreferencesRepository(),
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();

    const tile = ValueKey('settingsExportDataTile');
    await tester.scrollUntilVisible(
      find.byKey(tile),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(tile));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byKey(tile), matching: find.text('Export data')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _dataManagementSection(), matching: find.byKey(tile)),
      findsOneWidget,
    );
    await tester.tap(find.byKey(tile));
    await tester.pumpAndSettle();

    expect(find.text('CSV_EXPORT'), findsOneWidget);
  });

  testWidgets('SS05f: Google Drive backup tile navigates to /settings/backup', (
    tester,
  ) async {
    final container = _makeContainer(
      prefs: _MockUserPreferencesRepository(),
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(_backupTile),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(_backupTile));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(_backupTile),
        matching: find.text('Google Drive backup'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _dataManagementSection(),
        matching: find.byKey(_backupTile),
      ),
      findsOneWidget,
    );
    final y = tester.getTopLeft(find.byKey(_backupTile)).dy;
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('settingsExportDataTile')))
          .dy,
      lessThan(y),
    );
    expect(tester.getTopLeft(find.byKey(_pendingTile)).dy, greaterThan(y));
    // Off by default: no overdue subtitle.
    expect(_backupSubtitle(tester), isNull);
    await tester.tap(find.byKey(_backupTile));
    await tester.pumpAndSettle();

    expect(find.text('BACKUP'), findsOneWidget);
  });

  for (final (label, frequency, ago, subtitle) in [
    (
      'Daily, 3 days ago',
      BackupFrequency.daily,
      const Duration(days: 3),
      'Last backup 3 days ago',
    ),
    (
      'Daily, never backed up',
      BackupFrequency.daily,
      null,
      'This device has no backup yet.',
    ),
    (
      'Daily, 30 hours ago',
      BackupFrequency.daily,
      const Duration(hours: 30),
      null,
    ),
    ('Off, 30 days ago', BackupFrequency.off, const Duration(days: 30), null),
    ('Off, never backed up', BackupFrequency.off, null, null),
    (
      'Daily, 47 h 59 m ago',
      BackupFrequency.daily,
      const Duration(hours: 47, minutes: 59),
      null,
    ),
    (
      'Daily, 48 h ago',
      BackupFrequency.daily,
      const Duration(hours: 48),
      'Last backup 2 days ago',
    ),
    (
      'Weekly, 13 d 23 h ago',
      BackupFrequency.weekly,
      const Duration(days: 13, hours: 23),
      null,
    ),
    (
      'Weekly, 14 d ago',
      BackupFrequency.weekly,
      const Duration(days: 14),
      'Last backup 14 days ago',
    ),
    // More than two periods ahead, so a check on the absolute difference
    // would show a subtitle.
    (
      'Daily, 3 days in the future',
      BackupFrequency.daily,
      const Duration(days: -3),
      null,
    ),
  ]) {
    // The 48 h and 14 d cases cannot tell >= from >: build reads
    // DateTime.now() a little after the test does.
    testWidgets('SS05g: backup tile subtitle with $label', (tester) async {
      final container = _makeContainer(
        prefs: _MockUserPreferencesRepository(),
        accountRepo: _MockAccountRepository(),
        currencyRepo: _MockCurrencyRepository(),
        fixed: _data(),
        backupFrequency: Stream.value(frequency),
        lastBackupAt: Stream.value(
          ago == null ? null : DateTime.now().subtract(ago),
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      expect(_backupSubtitle(tester), subtitle);
    });
  }

  for (final (label, lastBackupAt) in [
    ('still loading', Stream.fromFuture(Completer<DateTime?>().future)),
    ('failing', Stream<DateTime?>.error(Exception('corrupt row'))),
  ]) {
    testWidgets('SS05g: no backup tile subtitle while last_backup_at is '
        '$label', (tester) async {
      final container = _makeContainer(
        prefs: _MockUserPreferencesRepository(),
        accountRepo: _MockAccountRepository(),
        currencyRepo: _MockCurrencyRepository(),
        fixed: _data(),
        backupFrequency: Stream.value(BackupFrequency.daily),
        lastBackupAt: lastBackupAt,
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_backupSubtitle(tester), isNull);
    });
  }

  testWidgets('SS05g: the backup tile subtitle fits at 2x text scale', (
    tester,
  ) async {
    final container = _makeContainer(
      prefs: _MockUserPreferencesRepository(),
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
      backupFrequency: Stream.value(BackupFrequency.daily),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container, textScale: 2.0));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(_backupTile),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final tile = tester.getRect(find.byKey(_backupTile));
    final subtitle = tester.getRect(
      find.descendant(
        of: find.byKey(_backupTile),
        matching: find.text('This device has no backup yet.'),
      ),
    );
    expect(tile.expandToInclude(subtitle), tile);
  });

  testWidgets(
    'SS05d: Pending transactions tile navigates to /settings/pending',
    (tester) async {
      final container = _makeContainer(
        prefs: _MockUserPreferencesRepository(),
        accountRepo: _MockAccountRepository(),
        currencyRepo: _MockCurrencyRepository(),
        fixed: _data(),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(_pendingTile),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(_pendingTile));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(_pendingTile),
          matching: find.text('Pending transactions'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _dataManagementSection(),
          matching: find.byKey(_pendingTile),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_pendingTile));
      await tester.pumpAndSettle();

      expect(find.text('PENDING_TRANSACTIONS'), findsOneWidget);
    },
  );

  final pendingRow = PendingTransaction(
    id: 1,
    source: 'recurring',
    amountMinorUnits: 1599,
    currency: _usd,
    categoryId: 1,
    accountId: 1,
    memo: 'Netflix',
    date: DateTime(2026, 5, 8),
    fetchedAt: DateTime(2026, 5, 8),
    recurringRuleId: 1,
  );
  for (final (label, pending, dotVisible) in [
    ('no pending rows', const PendingState.empty(), false),
    (
      'a visible pending row',
      PendingState.data(items: [pendingRow], skippingId: null),
      true,
    ),
    (
      'only the row inside the skip-undo window',
      PendingState.data(items: [pendingRow], skippingId: 1),
      false,
    ),
  ]) {
    testWidgets('SS05e: pending dot visible=$dotVisible with $label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final container = _makeContainer(
        prefs: _MockUserPreferencesRepository(),
        accountRepo: _MockAccountRepository(),
        currencyRepo: _MockCurrencyRepository(),
        fixed: _data(),
        pending: pending,
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      final dot = tester.widget<Badge>(
        find.byKey(
          const ValueKey('settingsPendingTransactionsDot'),
          skipOffstage: false,
        ),
      );
      expect(dot.isLabelVisible, dotVisible);
      expect(
        find.bySemanticsLabel(
          RegExp('Waiting for approval'),
          skipOffstage: false,
        ),
        dotVisible ? findsOneWidget : findsNothing,
      );
      handle.dispose();
    });
  }

  testWidgets(
    'SS06: locale change propagates visible strings without manual nav',
    (tester) async {
      // Renders at en first, then swaps to zh_TW via MaterialApp.locale
      // — the same effect the M4 localePreferenceProvider drives in prod
      // when SettingsController.setLocale writes to prefs. We verify that
      // section headers update live without touching the router.
      final prefs = _MockUserPreferencesRepository();
      final accountRepo = _MockAccountRepository();
      final currencyRepo = _MockCurrencyRepository();

      final container = _makeContainer(
        prefs: prefs,
        accountRepo: accountRepo,
        currencyRepo: currencyRepo,
        fixed: _data(),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(container: container, locale: const Locale('zh', 'TW')),
      );
      await tester.pumpAndSettle();
      expect(find.text('外觀'), findsOneWidget);
      expect(find.text('Appearance'), findsNothing);
    },
  );

  testWidgets(
    'SS06b: language selector writes via setLocale before the app repumps',
    (tester) async {
      final prefs = _MockUserPreferencesRepository();
      final accountRepo = _MockAccountRepository();
      final currencyRepo = _MockCurrencyRepository();
      when(() => prefs.setLocale(const Locale('zh', 'TW')))
          .thenAnswer((_) async {});

      final container = _makeContainer(
        prefs: prefs,
        accountRepo: accountRepo,
        currencyRepo: currencyRepo,
        fixed: _data(),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('languageOption:zh_TW')));
      await tester.pumpAndSettle();

      verify(() => prefs.setLocale(const Locale('zh', 'TW'))).called(1);
    },
  );

  testWidgets('SS07: 2x text scale survives without layout overflow', (
    tester,
  ) async {
    final prefs = _MockUserPreferencesRepository();
    final accountRepo = _MockAccountRepository();
    final currencyRepo = _MockCurrencyRepository();

    final container = _makeContainer(
      prefs: prefs,
      accountRepo: accountRepo,
      currencyRepo: currencyRepo,
      fixed: _data(),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container, textScale: 2.0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('SS08: no new-version badge without an available update', (
    tester,
  ) async {
    final container = _makeContainer(
      prefs: _MockUserPreferencesRepository(),
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();

    expect(find.byKey(_badgeKey, skipOffstage: false), findsNothing);
  });

  testWidgets('SS09: new-version badge shows when an update is available', (
    tester,
  ) async {
    final container = _makeContainer(
      prefs: _MockUserPreferencesRepository(),
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
      update: _update,
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(_badgeKey),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(
      find.descendant(
        of: find.byKey(_badgeKey),
        matching: find.text('new version'),
      ),
      findsOneWidget,
    );
    // The badge opens the provider's ABI-specific APK URL.
    expect(
      tester
          .widget<NewVersionBadge>(find.byType(NewVersionBadge))
          .update
          .apkUrl,
      _update.apkUrl,
    );
  });

  testWidgets('SS10: new-version badge survives 2x text scale', (tester) async {
    final container = _makeContainer(
      prefs: _MockUserPreferencesRepository(),
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
      update: _update,
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container, textScale: 2.0));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(_badgeKey),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(_badgeKey), findsOneWidget);
  });

  testWidgets('SS11: footer shows the installed version and build number', (
    tester,
  ) async {
    final container = _makeContainer(
      prefs: _MockUserPreferencesRepository(),
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
      appVersion: (version: '1.2.3', buildNumber: '45'),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();

    expect(find.text('v1.2.3+45', skipOffstage: false), findsOneWidget);
  });

  testWidgets('SS12: a failed theme write shows the generic error snackbar', (
    tester,
  ) async {
    final prefs = _MockUserPreferencesRepository();
    when(() => prefs.setThemeMode(ThemeMode.dark))
        .thenThrow(Exception('write failed'));
    final container = _makeContainer(
      prefs: prefs,
      accountRepo: _MockAccountRepository(),
      currencyRepo: _MockCurrencyRepository(),
      fixed: _data(),
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_wrap(container: container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(_genericError), findsOneWidget);
  });

  testWidgets(
    'SS13: a failed language write shows the generic error snackbar',
    (tester) async {
      final prefs = _MockUserPreferencesRepository();
      when(() => prefs.setLocale(const Locale('zh', 'TW')))
          .thenThrow(Exception('write failed'));
      final container = _makeContainer(
        prefs: prefs,
        accountRepo: _MockAccountRepository(),
        currencyRepo: _MockCurrencyRepository(),
        fixed: _data(),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('languageOption:zh_TW')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(_genericError), findsOneWidget);
    },
  );

  testWidgets(
    'SS14: a failed default-currency write shows the generic error snackbar',
    (tester) async {
      final prefs = _MockUserPreferencesRepository();
      final currencyRepo = _MockCurrencyRepository();
      when(() => currencyRepo.watchAll())
          .thenAnswer((_) => Stream.value(const [_usd, _jpy]));
      when(() => prefs.setDefaultCurrency('JPY'))
          .thenThrow(Exception('write failed'));
      final container = _makeContainer(
        prefs: prefs,
        accountRepo: _MockAccountRepository(),
        currencyRepo: currencyRepo,
        fixed: _data(),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(_wrap(container: container));
      await tester.pumpAndSettle();

      const tile = ValueKey('settingsDefaultCurrencyTile');
      await tester.scrollUntilVisible(
        find.byKey(tile),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(tile));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('currencyPicker:JPY')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(_genericError), findsOneWidget);
    },
  );
}

const _pendingTile = ValueKey('settingsPendingTransactionsTile');
const _backupTile = ValueKey('settingsBackupTile');

/// The backup tile's subtitle text, or null without one.
String? _backupSubtitle(WidgetTester tester) =>
    (tester
                .widget<ListTile>(find.byKey(_backupTile, skipOffstage: false))
                .subtitle
            as Text?)
        ?.data;

Finder _dataManagementSection() => find.byWidgetPredicate(
  (w) => w is SettingsSection && w.title == 'Data Management',
);
