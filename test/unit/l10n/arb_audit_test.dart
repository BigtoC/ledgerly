// Standing regression guard for the M2 Stream C ARB key inventory.
//
// Parses all four source ARB files as JSON and asserts the invariants
// documented in `docs/plans/m2-core-utilities/stream-c-theme-l10n.md`
// §8.6 assertions (1–4):
//
//   1. Every key present in `app_en.arb` (excluding `@`-prefixed metadata)
//      is present in `app_zh_TW.arb` AND `app_zh_CN.arb`.
//   2. No key is present in `app_zh_TW.arb` or `app_zh_CN.arb` that is
//      absent from `app_en.arb`.
//   3. `app_zh.arb` contains exactly one non-metadata key: `appTitle`
//      (CLAUDE.md pin: removing or expanding this breaks `flutter pub get`).
//   4. `app_en.arb` contains all stream-owned keys from the plan §5.2–§5.5
//      inventory, plus `appTitle`.
//
// This test runs under `dart test` (pure VM) — no Flutter binding, no
// widget pumps — so it stays fast and is the first thing CI can reject a
// rogue ARB edit against.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _l10nDir = 'l10n';

/// Non-metadata keys defined by plan §5.2–§5.5 plus `appTitle`.
/// Order mirrors the plan tables so a diff against this list maps 1:1 to
/// the §5 inventory rows.
const Set<String> _expectedEnKeys = <String>{
  // M0-seeded.
  'appTitle',

  // §5.2 Group S — Shell / Nav / Common.
  'navHome',
  'navAnalysis',
  'navSettings',
  'commonSave',
  'commonCancel',
  'commonDelete',
  'commonUndo',
  'transactionTypeExpense',
  'transactionTypeIncome',
  'homeEmptyTitle',
  'homeEmptyCta',
  'homeFabLabel',
  'homeSummaryTodayExpense',
  'homeSummaryTodayIncome',
  'homeSummaryMonthNet',
  'errorSnackbarGeneric',

  // §5.3 Group P — Splash + splash-settings.
  'splashEnter',
  'splashSetStartDate',
  'splashDayCountLabel',
  'settingsSplashSection',
  'settingsSplashEnabled',
  'settingsSplashStartDate',
  'settingsSplashDisplayText',
  'settingsSplashButtonLabel',
  'settingsSplashPreviewCta',

  // §5.4 Group C — Seeded expense categories.
  'categoryFood',
  'categoryDrinks',
  'categoryTransportation',
  'categoryShopping',
  'categoryHousing',
  'categoryEntertainment',
  'categoryMedical',
  'categoryEducation',
  'categoryPersonal',
  'categoryTravel',
  'categoryThreeC',
  'categoryMiscellaneous',
  'categoryOther',
  'categoryInvestment',

  // §5.4 Group C — Seeded income categories.
  'categoryIncomeSalary',
  'categoryIncomeFreelance',
  'categoryIncomeInvestment',
  'categoryIncomeGift',
  'categoryIncomeOther',

  // §5.5 Group A — Seeded account types.
  'accountTypeCash',
  'accountTypeInvestment',

  // M5 Wave 1 — Categories slice UI keys
  // (docs/plans/m5-ui-feature-slices/wave-1/categories-plan.md §3.2).
  'categoriesManageTitle',
  'categoriesAddCta',
  'categoriesSectionExpense',
  'categoriesSectionIncome',
  'categoriesFormNameLabel',
  'categoriesFormIconLabel',
  'categoriesFormColorLabel',
  'categoriesFormTypeLabel',
  'categoriesFormTypeLockedHint',
  'categoriesArchiveUndoSnackbar',
  'categoriesDeleteConfirmTitle',
  'categoriesDeleteConfirmBody',
  'categoriesPickerTitleExpense',
  'categoriesPickerTitleIncome',
  'categoriesPickerEmptyCta',
  // Wave 4 §3.2 rename: was commonArchive — only categories used it.
  'categoriesArchiveAction',
  // Localized messages for blocked commands, mapped from the categories
  // command outcomes (were raw repository exception strings).
  'categoriesDeleteInUseError',
  'categoriesArchiveRecurringRuleError',

  // M5 Wave 1 — Accounts slice UI keys
  // (docs/plans/m5-ui-feature-slices/wave-1/accounts-plan.md §3.2).
  'accountsArchivedSectionLabel',
  'accountsSetDefaultAction',
  'accountsDefaultBadge',
  'accountsArchiveAction',
  'accountsDeleteAction',
  'accountsArchiveUndoSnackbar',
  'accountsDeleteConfirmTitle',
  'accountsDeleteConfirmBody',
  'accountsArchiveLastActiveBlocked',
  'accountsDeleteDefaultBlockedTitle',
  'accountsDeleteDefaultBlockedBody',
  // Localized messages for blocked commands, mapped from the accounts
  // command outcomes (were the generic error).
  'accountsArchiveRecurringRuleError',
  'accountsDeleteInUseError',
  'accountFormCurrencyLockedError',
  'accountsFormAddTitle',
  'accountsFormEditTitle',
  'accountsFormName',
  'accountsFormType',
  'accountsFormCurrency',
  'accountsFormOpeningBalance',
  'accountsFormIcon',
  'accountsFormColor',
  'accountsFormPickType',
  'accountsFormPickCurrency',
  'accountsFormNotFound',
  'accountsTypePickerTitle',
  'accountsTypeCreateInlineCta',
  'accountsTypeFormTitle',
  'accountsTypeFormName',
  'accountsTypeFormDefaultCurrency',
  'accountsCurrencyPickerTitle',

  // M5 Wave 1 — Settings slice UI keys
  // (docs/plans/m5-ui-feature-slices/wave-1/settings-plan.md §3.2).
  'settingsSectionAppearance',
  'settingsSectionGeneral',
  'settingsThemeLabel',
  'settingsThemeLight',
  'settingsThemeDark',
  'settingsLanguageLabel',
  'settingsLanguageSystem',
  'settingsLanguageEnglish',
  'settingsLanguageZhTw',
  'settingsLanguageZhCn',
  'settingsDefaultCurrencyLabel',
  'settingsDefaultCurrencyPickerTitle',
  'settingsManageCategories',
  'settingsSplashDisplayTextHint',

  // M5 Wave 2 — Transactions slice UI keys
  // (docs/plans/m5-ui-feature-slices/wave-2-transactions-plan.md §4.2).
  'txAddTitle',
  'txEditTitle',
  'txCategoryLabel',
  'txCategoryEmpty',
  'txAccountLabel',
  'txAccountEmpty',
  'txAccountPickerTitle',
  'txDateLabel',
  'txMemoLabel',
  'txMemoSuggestionsMore',
  'txMemoPickerTitle',
  'txAmountRequired',
  'txCreateAccountCta',
  'txTransactionNotFound',
  'txSaveFailedSnackbar',
  'txDeleteFailedSnackbar',
  'txDeleteConfirmTitle',
  'txDeleteConfirmBody',
  'txDiscardConfirmTitle',
  'txDiscardConfirmBody',
  'txCurrencyChangeConfirmTitle',
  'txCurrencyChangeConfirmBody',
  'txKeypadClear',
  'txKeypadBackspace',
  // Wave 4 §3.2 rename: was commonDiscard — only transactions used it.
  'txDiscardAction',
  // Task 4 — operator key semantics labels.
  'txKeypadAdd',
  'txKeypadSubtract',
  'txKeypadMultiply',
  'txKeypadDivide',
  'txKeypadEquals',
  'txKeypadPercent',

  // M5 Wave 3 — Home slice UI keys
  // (docs/plans/m5-ui-feature-slices/wave-3-home-plan.md §4.2).
  'homeDeleteUndoSnackbar',
  'homeDayLabelToday',
  'homeDayNavPrevLabel',
  'homeDayNavNextLabel',

  // Home calendar-day browsing + transaction currency (plan 2026-04-28).
  'homeEmptyDayMessage',
  'homeJumpToToday',
  'txCurrencyLabel',
  'txCurrencyPickerTitle',
  'txCurrencySearchHint',
  'txCurrencyChangeConfirmAction',
  'txAmountPlaceholderInCurrency',
  'txCurrencyPickerNoResults',
  'txCurrencyPickerChangeConfirmBody',
  'accountsBalanceMore',
  'currencyUsd',
  'currencyEur',
  'currencyJpy',
  'currencyTwd',
  'currencyCny',
  'currencyHkd',
  'currencyGbp',
  'currencyCad',
  'currencySgd',
  'currencyAud',
  'currencyNzd',

  // Task 4 — Dedicated shopping list screen + delete/undo.
  'shoppingListScreenTitle',
  'shoppingListDeleteUndoSnackbar',
  'shoppingListDeleteAction',
  'shoppingListScreenEmptyBody',
  'shoppingListScreenEmptyCta',
  'shoppingListScreenRetry',

  // Task 5 — Transaction form reuse for shopping-list drafts.
  'shoppingListEditDraftTitle',
  'shoppingListAddToListAction',
  'shoppingListSaveDraftAction',
  'shoppingListSaveToTransactionAction',
  'shoppingListArchivedAccountWarning',
  'shoppingListArchivedCategoryWarning',
  'shoppingListSaveFailedSnackbar',
  'shoppingListConvertFailedSnackbar',
  'shoppingListDraftNotFoundSnackbar',

  // Task 6 — Routing and localization.
  'shoppingListSavedDraftSnackbar',
  'shoppingListConvertedSnackbar',

  // Refactor: rename Accounts tab → Analysis, relocate account management to Settings.
  // (docs/superpowers/plans/2026-05-05-analysis-and-account-settings.md)
  'manageAccountsTitle',
  'manageAccountsCreateCta',
  'manageAccountsSetDefaultSuccess',
  'manageAccountsSetDefaultFailed',
  'manageAccountsLoadError',
  'manageAccountsTileSubtitleMore',
  'manageAccountsTileSubtitleAddCta',
  'manageAccountsBodyEmpty',

  // Recurring transactions feature
  // (docs/superpowers/plans/2026-05-07-recurring-transactions.md).
  'settingsRecurringTile',
  'recurringRulesTitle',
  'recurringEmptyHeading',
  'recurringEmptyBody',
  'recurringEmptyCta',
  'recurringFabNew',
  'recurringRulesLoadError',
  'recurringRulesLoadRetry',
  'recurringTileNextDue',
  'recurringTilePaused',
  'recurringSwipePause',
  'recurringSwipeResume',
  'recurringSwipeDelete',
  'recurringPausedSnack',
  'recurringResumedSnack',
  'recurringDeletedSnack',
  'recurringFormCreateTitle',
  'recurringFormEditTitle',
  'recurringFormNamePlaceholder',
  'recurringFrequencyDaily',
  'recurringFrequencyWeekly',
  'recurringFrequencyMonthly',
  'recurringFrequencyYearly',
  'recurringDailyHelper',
  'recurringDayOfMonthHint',
  'recurringFieldRequired',
  'recurringSaveCreate',
  'recurringSaveUpdate',
  'recurringSavedCreate',
  'recurringSavedUpdate',
  'recurringDeleteRule',
  'recurringDeleteConfirm',
  'recurringEditWillNotAffectPending',
  'recurringRuleHasError',
  'recurringSavedButGenerationFailed',
  // Pending approval on Home
  // (docs/superpowers/specs/2026-05-08-pending-approval-on-home-design.md).
  'homePendingSectionTitle',
  'homePendingApprove',
  'homePendingSkip',
  'homePendingApprovedSnack',
  'homePendingSkippedSnack',
  'homePendingLoadError',
  'homePendingShowMore',
  'homePendingShowFewer',

  // Transaction search on Analysis tab
  // (docs/superpowers/plans/2026-05-09-transaction-search-implementation.md).
  'analysisTitle',
  'analysisSearchPrompt',
  'analysisNoResults',
  'analysisTransactionCount',
  'analysisSearchTotal',
  'analysisErrorMessage',

  // Multi-currency conversion (Phase 2)
  // (docs/superpowers/plans/2026-05-15-multi-currency-conversion.md).
  'approximatelyPrefix',
  'convertedTotalLabel',
  'homeSummaryUnconvertedHeader',

  // Home summary card redesign.
  'homeSummaryDayNet',
  'homeSummaryRatioLabel',

  // Basic charts (Phase 2)
  // (docs/superpowers/plans/2026-05-19-basic-charts.md).
  'chartsPeriodDay',
  'chartsPeriodWeek',
  'chartsPeriodMonth',
  'chartsPeriodYear',
  'chartsTypeExpense',
  'chartsTypeIncome',
  'chartsDimensionCategory',
  'chartsDimensionAccount',
  'chartsDimensionCurrency',
  'chartsMixedCurrencies',
  'chartsRatesRequired',
  'chartsTotal',
  'chartsAutoSwitchedToCurrency',
  'chartsPieChart',
  'chartsBarChart',
  'chartsExcludedCurrencies',

  // Chart slice drill-down (2026-05-22)
  // (docs/superpowers/plans/2026-05-22-chart-slice-drilldown.md §9).
  'analysisDrilldownEmpty',
  'analysisDrilldownShowMore',
  'analysisRatesStale',

  // App update check (2026-10)
  'settingsNewVersionBadge',
  'settingsNewVersionOpenFailed',

  // In-app update (2026-10-30)
  // (docs/superpowers/plans/2026-10-30-in-app-apk-update.md Task 6).
  'settingsUpdateConfirmTitle',
  'settingsUpdateConfirmBody',
  'settingsUpdateDownloadAction',
  'settingsUpdateDownloading',
  'settingsUpdateInstall',
  'settingsUpdateInstalling',
  'settingsUpdatePermissionNeeded',
  'settingsUpdateFailedNetwork',
  'settingsUpdateFailedChecksum',
  'settingsUpdateFailedStorage',
  'settingsUpdateFailedSignature',
  'settingsUpdateFailedGeneric',
  'settingsUpdateOpenInBrowser',

  // CSV import.
  // (docs/superpowers/specs/2026-10-30-csv-import-design.md § Localization).
  'settingsImportCsvTile',
  'csvImportTitle',
  'csvImportIntro',
  'csvImportPrivacyNote',
  'csvImportChooseFile',
  'csvImportReading',
  'csvImportErrorNotUtf8',
  'csvImportErrorEmpty',
  'csvImportErrorMissingColumns',
  'csvImportErrorParse',
  'csvImportErrorRead',
  'csvImportErrorCommit',
  'csvImportChooseAnother',
  'csvImportBalanceNote',
  'csvImportSectionAccounts',
  'csvImportSectionCategories',
  'csvImportSectionSkipped',
  'csvImportRowCount',
  'csvImportAccountNeedsChoice',
  'csvImportAccountMatchedByType',
  'csvImportNewBadge',
  'csvImportAccountUseExisting',
  'csvImportAccountArchived',
  'csvImportAccountCreate',
  'csvImportAccountCreateWithType',
  'csvImportCategoriesExisting',
  'csvImportCategoriesNew',
  'csvImportDuplicates',
  'csvImportInvalidRows',
  'csvImportNothingToImport',
  'csvImportRowErrorLine',
  'csvImportReasonColumnCount',
  'csvImportReasonEmptyAccount',
  'csvImportReasonEmptyCategory',
  'csvImportReasonInvalidAmount',
  'csvImportReasonZeroAmount',
  'csvImportReasonUnknownCurrency',
  'csvImportReasonInvalidDate',
  'csvImportReasonInvalidType',
  'csvImportConfirm',
  'csvImportImporting',
  'csvImportDoneTitle',
  'csvImportDoneImported',
  'csvImportDoneCreated',
  'csvImportDoneSkipped',
  'csvImportDone',

  // Data management + CSV export.
  'settingsSectionDataManagement',
  'settingsExportDataTile',
  'csvExportTitle',
  'settingsPendingTransactionsTile',
  'settingsPendingTransactionsDotSemantics',
  'pendingTransactionsTitle',
  'pendingTransactionsEmpty',
  'csvExportIntro',
  'csvExportPrivacyNote',
  'csvExportEmpty',
  'csvExportRange',
  'csvExportFullRange',
  'csvExportButton',
  'csvExportDone',
  'csvExportFailed',
  'csvExportNoneInRange',

  // Analysis redesign (2026-11-02)
  // (docs/superpowers/plans/2026-11-02-analysis-redesign.md § 5, PR A).
  'chartsNetToday',
  'chartsNetThisWeek',
  'chartsNetThisMonth',
  'chartsNetThisYear',
  'chartsNetAllTime',
  'chartsCaptionToday',
  'chartsCaptionThisWeek',
  'chartsCaptionThisMonth',
  'chartsCaptionThisYear',
  'chartsBreakdownExpense',
  'chartsBreakdownIncome',
  'chartsTotalExpense',
  'chartsTotalIncome',
  'chartsAccountExpense',
  'chartsAccountIncome',
  'chartsShareOfExpense',
  'chartsShareOfIncome',
  'chartsCategoryCount',
  'chartsAccountCount',
  'chartsCurrencyCount',
  'chartsTrendDailySpending',
  'chartsTrendMonthlySpending',
  'chartsTrendDailyIncome',
  'chartsTrendMonthlyIncome',
  'chartsAvgPerDay',
  'chartsAvgPerMonth',
  'analysisSearchHint',
  'analysisSearchOpen',
  'analysisSearchClose',
  'chartsAllAccounts',
  'chartsAccountFilterLabel',
  'chartsFilterByAccount',
  'chartsFilterSheetSubtitle',
  'chartsPeriodAll',
  'chartsAllTime',
  'chartsSeeCategoriesIn',
  'chartsClearSliceFilter',
  'chartsCloseTransactions',
  'chartsEmptyTitleExpense',
  'chartsEmptyTitleIncome',
  'chartsEmptyTitleAccountExpense',
  'chartsEmptyTitleAccountIncome',
  'chartsEmptySwitchType',
  'chartsEmptyPickAnother',
  'chartsPreviousPeriod',
  'chartsNextPeriod',

  // Analysis period picker (issue #73)
  // (docs/superpowers/specs/2026-11-03-analysis-period-picker-design.md).
  'chartsPickDay',
  'chartsPickWeek',
  'chartsPickMonth',
  'chartsPickYear',
  'chartsPickerSelected',
  'chartsPickerOpenLabel',
  'chartsPickerWeekColumn',
  'chartsPickerWeekNumber',
  'chartsPickerWeekRow',
  'chartsPickerChooseMonth',
  'chartsPickerChooseYear',
  'chartsPickerPreviousMonth',
  'chartsPickerNextMonth',
  'chartsPickerPreviousYear',
  'chartsPickerNextYear',
  'chartsPickerRecordsStart',

  // Cloud backup (issue #157) (docs/superpowers/specs/2026-11-23-cloud-backup-design.md).
  'settingsBackupTile',
  'backupTitle',
  'backupIntro',
  'backupScopeNote',
  'backupPrivacyNote',
  'backupSectionAccount',
  'backupConnect',
  'backupReconnectNeeded',
  'backupReconnect',
  'backupDisconnect',
  'backupDisconnectConfirmTitle',
  'backupDisconnectConfirmBody',
  'backupSectionAutomatic',
  'backupFrequencyOff',
  'backupFrequencyDaily',
  'backupFrequencyWeekly',
  'backupAutomaticNote',
  'backupNow',
  'backupBackingUp',
  'backupLastBackup',
  'backupNoBackupYet',
  'backupTileOverdue',
  'backupSectionList',
  'backupListEmpty',
  'backupLoadFailed',
  'backupRetry',
  'backupThisDevice',
  'backupEntryDetails',
  'backupEntryNeedsUpdate',
  'backupRestore',
  'backupRestoreConfirmTitle',
  'backupRestoreConfirmBody',
  'backupRestoreOfferTitle',
  'backupRestoreOfferBody',
  'backupRestoring',
  'backupBusy',
  'backupRestoreFailedSnackbar',
  'backupDeleteConfirmTitle',
  'backupDeleteConfirmBody',
  'backupFailedNoNetwork',
  'backupFailedStorageFull',
  'backupFailedNewerSchema',
  'backupFailedCorrupt',
};

Map<String, dynamic> _readArb(String fileName) {
  final file = File('$_l10nDir/$fileName');
  expect(
    file.existsSync(),
    isTrue,
    reason:
        '$fileName is missing from /$_l10nDir — CLAUDE.md pin requires '
        'all four ARB files (including the minimal app_zh.arb fallback) '
        'to stay present.',
  );
  final raw = file.readAsStringSync();
  return jsonDecode(raw) as Map<String, dynamic>;
}

/// Returns only non-metadata keys (drops both `@@locale` and any `@foo`
/// description/placeholder block).
Set<String> _translationKeys(Map<String, dynamic> arb) {
  return arb.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  group('ARB audit (plan §8.6)', () {
    late Map<String, dynamic> en;
    late Map<String, dynamic> zh;
    late Map<String, dynamic> zhTw;
    late Map<String, dynamic> zhCn;

    setUpAll(() {
      en = _readArb('app_en.arb');
      zh = _readArb('app_zh.arb');
      zhTw = _readArb('app_zh_TW.arb');
      zhCn = _readArb('app_zh_CN.arb');
    });

    test('(1) every EN key is present in zh_TW and zh_CN', () {
      final enKeys = _translationKeys(en);
      final zhTwKeys = _translationKeys(zhTw);
      final zhCnKeys = _translationKeys(zhCn);

      final missingInTw = enKeys.difference(zhTwKeys);
      final missingInCn = enKeys.difference(zhCnKeys);

      expect(
        missingInTw,
        isEmpty,
        reason:
            'app_zh_TW.arb is missing keys present in app_en.arb: '
            '$missingInTw',
      );
      expect(
        missingInCn,
        isEmpty,
        reason:
            'app_zh_CN.arb is missing keys present in app_en.arb: '
            '$missingInCn',
      );
    });

    test('(2) zh_TW and zh_CN do not contain keys absent from EN', () {
      final enKeys = _translationKeys(en);
      final zhTwKeys = _translationKeys(zhTw);
      final zhCnKeys = _translationKeys(zhCn);

      final extraInTw = zhTwKeys.difference(enKeys);
      final extraInCn = zhCnKeys.difference(enKeys);

      expect(
        extraInTw,
        isEmpty,
        reason:
            'app_zh_TW.arb has keys absent from app_en.arb '
            '(template-arb-file is app_en.arb): $extraInTw',
      );
      expect(
        extraInCn,
        isEmpty,
        reason:
            'app_zh_CN.arb has keys absent from app_en.arb '
            '(template-arb-file is app_en.arb): $extraInCn',
      );
    });

    test('(3) app_zh.arb contains exactly one non-metadata key: appTitle', () {
      final zhKeys = _translationKeys(zh);
      expect(
        zhKeys,
        equals(<String>{'appTitle'}),
        reason:
            'CLAUDE.md pin: app_zh.arb is the Chinese base-fallback '
            'required by flutter_localizations codegen and must contain '
            'only appTitle. Anything else risks rendering unreviewed '
            'English copy to users on unspecified Chinese locales.',
      );
    });

    test('(4) app_en.arb carries every stream-owned key from §5.2–§5.5', () {
      final enKeys = _translationKeys(en);

      final missing = _expectedEnKeys.difference(enKeys);
      final unexpected = enKeys.difference(_expectedEnKeys);

      expect(
        missing,
        isEmpty,
        reason:
            'app_en.arb is missing stream-owned keys from plan §5: '
            '$missing',
      );
      expect(
        unexpected,
        isEmpty,
        reason:
            'app_en.arb has keys not in plan §5 — either the plan '
            'needs an update or the ARB drifted: $unexpected',
      );
    });
  });
}
