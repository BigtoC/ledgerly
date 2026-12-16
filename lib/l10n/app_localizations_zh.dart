// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Ledgerly';

  @override
  String get navHome => 'Home';

  @override
  String get navAnalysis => 'Analysis';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get categoriesArchiveAction => 'Archive';

  @override
  String get commonUndo => 'Undo';

  @override
  String get txDiscardAction => 'Discard';

  @override
  String get transactionTypeExpense => 'Expense';

  @override
  String get transactionTypeIncome => 'Income';

  @override
  String get homeEmptyTitle => 'No transactions yet';

  @override
  String get homeEmptyCta => 'Log first transaction';

  @override
  String get homeFabLabel => 'Add transaction';

  @override
  String get homeSummaryTodayExpense => 'Expense';

  @override
  String get homeSummaryTodayIncome => 'Income';

  @override
  String get homeSummaryMonthNet => 'Month net';

  @override
  String get homeSummaryDayNet => 'Day net';

  @override
  String homeSummaryRatioLabel(int incomePercent, int expensePercent) {
    return 'Income $incomePercent%, expense $expensePercent%';
  }

  @override
  String get errorSnackbarGeneric => 'Something went wrong. Please try again.';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryDrinks => 'Drinks';

  @override
  String get categoryTransportation => 'Transportation';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryHousing => 'Housing';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryMedical => 'Medical';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryTravel => 'Travel';

  @override
  String get categoryThreeC => '3C';

  @override
  String get categoryMiscellaneous => 'Miscellaneous';

  @override
  String get categoryOther => 'Other';

  @override
  String get categoryInvestment => 'Investment';

  @override
  String get categoryIncomeSalary => 'Salary';

  @override
  String get categoryIncomeFreelance => 'Freelance';

  @override
  String get categoryIncomeInvestment => 'Investment';

  @override
  String get categoryIncomeGift => 'Gift';

  @override
  String get categoryIncomeOther => 'Other Income';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeInvestment => 'Investment';

  @override
  String get splashEnter => 'Enter';

  @override
  String get splashSetStartDate => 'Set start date';

  @override
  String get splashDayCountLabel => 'days';

  @override
  String get settingsSplashSection => 'Splash screen';

  @override
  String get settingsSplashEnabled => 'Show splash screen';

  @override
  String get settingsSplashStartDate => 'Start date';

  @override
  String get settingsSplashDisplayText => 'Display text';

  @override
  String get settingsSplashButtonLabel => 'Button label';

  @override
  String get settingsSplashPreviewCta => 'Preview splash screen';

  @override
  String get categoriesManageTitle => 'Manage categories';

  @override
  String get categoriesAddCta => 'Add category';

  @override
  String get categoriesSectionExpense => 'Expense';

  @override
  String get categoriesSectionIncome => 'Income';

  @override
  String get categoriesFormNameLabel => 'Name';

  @override
  String get categoriesFormIconLabel => 'Icon';

  @override
  String get categoriesFormColorLabel => 'Color';

  @override
  String get categoriesFormTypeLabel => 'Type';

  @override
  String get categoriesFormTypeLockedHint =>
      'Type cannot change after first use';

  @override
  String get categoriesArchiveUndoSnackbar => 'Category archived';

  @override
  String get categoriesDeleteConfirmTitle => 'Delete category?';

  @override
  String get categoriesDeleteConfirmBody => 'This cannot be undone.';

  @override
  String get categoriesDeleteInUseError =>
      'This category is still in use, so it can\'t be deleted.';

  @override
  String get categoriesArchiveRecurringRuleError =>
      'An active recurring transaction uses this category, so it can\'t be archived.';

  @override
  String get categoriesPickerTitleExpense => 'Pick expense category';

  @override
  String get categoriesPickerTitleIncome => 'Pick income category';

  @override
  String get categoriesPickerEmptyCta => 'No categories yet — Create one';

  @override
  String get accountsArchivedSectionLabel => 'Archived';

  @override
  String get accountsSetDefaultAction => 'Set as default';

  @override
  String get accountsDefaultBadge => 'Default';

  @override
  String get accountsArchiveAction => 'Archive';

  @override
  String get accountsDeleteAction => 'Delete';

  @override
  String get accountsArchiveUndoSnackbar => 'Account archived';

  @override
  String get accountsDeleteConfirmTitle => 'Delete account?';

  @override
  String get accountsDeleteConfirmBody => 'This cannot be undone.';

  @override
  String get accountsArchiveLastActiveBlocked =>
      'Cannot archive the only active account';

  @override
  String get accountsDeleteDefaultBlockedTitle => 'Change default account';

  @override
  String get accountsDeleteDefaultBlockedBody =>
      'Choose another default account before deleting this one.';

  @override
  String get accountsArchiveRecurringRuleError =>
      'An active recurring transaction uses this account, so it can\'t be archived.';

  @override
  String get accountsDeleteInUseError =>
      'This account is still in use, so it can\'t be deleted.';

  @override
  String get accountsFormAddTitle => 'New account';

  @override
  String get accountsFormEditTitle => 'Edit account';

  @override
  String get accountsFormName => 'Name';

  @override
  String get accountsFormType => 'Account type';

  @override
  String get accountsFormCurrency => 'Currency';

  @override
  String get accountsFormOpeningBalance => 'Opening balance';

  @override
  String get accountsFormIcon => 'Icon';

  @override
  String get accountsFormColor => 'Color';

  @override
  String get accountsFormPickType => 'Pick account type';

  @override
  String get accountsFormPickCurrency => 'Pick currency';

  @override
  String get accountsFormNotFound => 'This account no longer exists.';

  @override
  String get accountFormCurrencyLockedError =>
      'This account\'s currency can\'t change because transactions or an active recurring transaction use it.';

  @override
  String get accountsTypePickerTitle => 'Pick account type';

  @override
  String get accountsTypeCreateInlineCta => 'Create new account type';

  @override
  String get accountsTypeFormTitle => 'New account type';

  @override
  String get accountsTypeFormName => 'Name';

  @override
  String get accountsTypeFormDefaultCurrency => 'Default currency';

  @override
  String get accountsCurrencyPickerTitle => 'Pick currency';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageZhTw => '繁體中文 (Traditional Chinese)';

  @override
  String get settingsLanguageZhCn => '简体中文 (Simplified Chinese)';

  @override
  String get settingsDefaultCurrencyLabel => 'Default currency';

  @override
  String get settingsDefaultCurrencyPickerTitle => 'Pick default currency';

  @override
  String get settingsManageCategories => 'Manage categories';

  @override
  String settingsSplashDisplayTextHint(String dateToken, String daysToken) {
    return 'Use $dateToken and $daysToken as placeholders';
  }

  @override
  String get txAddTitle => 'Add transaction';

  @override
  String get txEditTitle => 'Edit transaction';

  @override
  String get txCategoryLabel => 'Category';

  @override
  String get txCategoryEmpty => 'Select a category';

  @override
  String get txAccountLabel => 'Account';

  @override
  String get txAccountEmpty => 'No active accounts — create one first';

  @override
  String get txAccountPickerTitle => 'Pick account';

  @override
  String get txDateLabel => 'Date';

  @override
  String get txMemoLabel => 'Memo';

  @override
  String get txMemoSuggestionsMore => 'More';

  @override
  String get txMemoPickerTitle => 'Memos';

  @override
  String get txAmountRequired => 'Enter an amount';

  @override
  String get txCreateAccountCta => 'Create account';

  @override
  String get txTransactionNotFound => 'Transaction not found';

  @override
  String get txSaveFailedSnackbar =>
      'Couldn’t save transaction. Please try again.';

  @override
  String get txDeleteFailedSnackbar =>
      'Couldn’t delete transaction. Please try again.';

  @override
  String get txDeleteConfirmTitle => 'Delete this transaction?';

  @override
  String get txDeleteConfirmBody =>
      'This permanently removes the transaction. This cannot be undone.';

  @override
  String get txDiscardConfirmTitle => 'Discard changes?';

  @override
  String get txDiscardConfirmBody => 'Your unsaved edits will be lost.';

  @override
  String get txCurrencyChangeConfirmTitle => 'Switch currency?';

  @override
  String get txCurrencyChangeConfirmBody =>
      'Switching to this account changes the currency. The current amount or calculation will be cleared.';

  @override
  String get txKeypadClear => 'Clear amount';

  @override
  String get txKeypadBackspace => 'Backspace';

  @override
  String get txKeypadAdd => 'Add';

  @override
  String get txKeypadSubtract => 'Subtract';

  @override
  String get txKeypadMultiply => 'Multiply';

  @override
  String get txKeypadDivide => 'Divide';

  @override
  String get txKeypadEquals => 'Equals';

  @override
  String get txKeypadPercent => 'Percent';

  @override
  String get homeEmptyDayMessage => 'No transaction';

  @override
  String get homeJumpToToday => 'Jump to today';

  @override
  String get homeDeleteUndoSnackbar => 'Transaction deleted';

  @override
  String get homeDayLabelToday => 'Today';

  @override
  String get homeDayNavPrevLabel => 'Previous day';

  @override
  String get homeDayNavNextLabel => 'Next day';

  @override
  String get txCurrencyLabel => 'Currency';

  @override
  String get txCurrencyPickerTitle => 'Pick currency';

  @override
  String get txCurrencySearchHint => 'Search currencies';

  @override
  String get txCurrencyChangeConfirmAction => 'Change and Clear';

  @override
  String txAmountPlaceholderInCurrency(String code) {
    return 'Enter amount in $code';
  }

  @override
  String get txCurrencyPickerNoResults => 'No currencies found';

  @override
  String get txCurrencyPickerChangeConfirmBody =>
      'Changing the currency will clear the current amount or calculation.';

  @override
  String accountsBalanceMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more',
      one: '+$count more',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListScreenTitle => 'Shopping list';

  @override
  String get shoppingListDeleteUndoSnackbar => 'Draft deleted';

  @override
  String get shoppingListDeleteAction => 'Delete';

  @override
  String get shoppingListScreenEmptyBody => 'No upcoming expenses saved';

  @override
  String get shoppingListScreenEmptyCta => 'Add to shopping list';

  @override
  String get shoppingListScreenRetry => 'Retry';

  @override
  String get currencyUsd => 'US Dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get currencyJpy => 'Japanese Yen';

  @override
  String get currencyTwd => 'New Taiwan Dollar';

  @override
  String get currencyCny => 'Chinese Yuan';

  @override
  String get currencyHkd => 'Hong Kong Dollar';

  @override
  String get currencyGbp => 'British Pound';

  @override
  String get currencyCad => 'Canadian Dollar';

  @override
  String get currencySgd => 'Singapore Dollar';

  @override
  String get currencyAud => 'Australian Dollar';

  @override
  String get currencyNzd => 'New Zealand Dollar';

  @override
  String get shoppingListEditDraftTitle => 'Edit Draft';

  @override
  String get shoppingListAddToListAction => 'Add to shopping list';

  @override
  String get shoppingListSaveDraftAction => 'Save draft';

  @override
  String get shoppingListSaveToTransactionAction => 'Save to transaction';

  @override
  String get shoppingListArchivedAccountWarning =>
      'Account is archived — replace before converting';

  @override
  String get shoppingListArchivedCategoryWarning =>
      'Category is archived — replace before converting';

  @override
  String get shoppingListSaveFailedSnackbar => 'Failed to save draft';

  @override
  String get shoppingListConvertFailedSnackbar => 'Failed to convert draft';

  @override
  String get shoppingListDraftNotFoundSnackbar => 'Draft not found';

  @override
  String get shoppingListSavedDraftSnackbar => 'Draft saved';

  @override
  String get shoppingListConvertedSnackbar => 'Draft converted to transaction';

  @override
  String get manageAccountsTitle => 'Manage accounts';

  @override
  String get manageAccountsCreateCta => 'Create account';

  @override
  String manageAccountsSetDefaultSuccess(String name) {
    return '$name is now the default account.';
  }

  @override
  String get manageAccountsSetDefaultFailed =>
      'Couldn\'t change default account. Try again.';

  @override
  String get manageAccountsLoadError => 'Couldn\'t load accounts.';

  @override
  String manageAccountsTileSubtitleMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' +$count more',
      one: ' +1 more',
    );
    return '$_temp0';
  }

  @override
  String get manageAccountsTileSubtitleAddCta => 'Add an account';

  @override
  String get manageAccountsBodyEmpty =>
      'No accounts yet. Create one to get started.';

  @override
  String get analysisTitle => 'Analysis';

  @override
  String get analysisSearchPrompt => 'Search memos to find transactions';

  @override
  String get analysisNoResults => 'No transactions found';

  @override
  String analysisTransactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transactions',
      one: '$countString transaction',
    );
    return '$_temp0';
  }

  @override
  String get analysisSearchTotal => 'Total';

  @override
  String get analysisErrorMessage => 'Something went wrong while searching';

  @override
  String get analysisDrilldownEmpty => 'No transactions in this period';

  @override
  String analysisDrilldownShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get analysisRatesStale => 'Using last known exchange rates';

  @override
  String get settingsRecurringTile => 'Recurring transactions';

  @override
  String get recurringRulesTitle => 'Recurring transactions';

  @override
  String get recurringEmptyHeading => 'No recurring rules yet';

  @override
  String get recurringEmptyBody =>
      'Set up a rule for rent, subscriptions, or any expense that repeats. Ledgerly will create a pending transaction for you on the due date.';

  @override
  String get recurringEmptyCta => 'Create rule';

  @override
  String get recurringFabNew => 'New rule';

  @override
  String get recurringRulesLoadError => 'Couldn\'t load your rules.';

  @override
  String get recurringRulesLoadRetry => 'Retry';

  @override
  String recurringTileNextDue(String date) {
    return 'Next: $date';
  }

  @override
  String get recurringTilePaused => 'Paused';

  @override
  String get recurringSwipePause => 'Pause';

  @override
  String get recurringSwipeResume => 'Resume';

  @override
  String get recurringSwipeDelete => 'Delete';

  @override
  String recurringPausedSnack(String ruleName) {
    return 'Paused — $ruleName';
  }

  @override
  String recurringResumedSnack(String ruleName, String date) {
    return 'Resumed — $ruleName, next due $date. Missed periods are not generated on resume.';
  }

  @override
  String get recurringDeletedSnack => 'Rule deleted';

  @override
  String get recurringFormCreateTitle => 'New rule';

  @override
  String get recurringFormEditTitle => 'Edit rule';

  @override
  String get recurringFormNamePlaceholder => 'Rule name';

  @override
  String get recurringFrequencyDaily => 'Daily';

  @override
  String get recurringFrequencyWeekly => 'Weekly';

  @override
  String get recurringFrequencyMonthly => 'Monthly';

  @override
  String get recurringFrequencyYearly => 'Yearly';

  @override
  String get recurringDailyHelper =>
      'Generates one pending transaction every day from today.';

  @override
  String get recurringDayOfMonthHint =>
      'If the month is shorter, the rule uses the last day of that month.';

  @override
  String get recurringFieldRequired => 'Required';

  @override
  String get recurringSaveCreate => 'Create';

  @override
  String get recurringSaveUpdate => 'Save';

  @override
  String get recurringSavedCreate => 'Rule created';

  @override
  String get recurringSavedUpdate => 'Rule updated';

  @override
  String get recurringDeleteRule => 'Delete rule';

  @override
  String get recurringDeleteConfirm =>
      'Delete this rule? Pending items already generated will remain in Pending Transactions.';

  @override
  String recurringEditWillNotAffectPending(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    return 'You have $countString pending item(s) from this rule. Edits below won\'t change them — approve or skip them on Home.';
  }

  @override
  String get recurringRuleHasError =>
      'This rule had a problem on the last sync.';

  @override
  String get recurringSavedButGenerationFailed =>
      'Saved — but the first run hit an issue. We\'ll retry on the next launch.';

  @override
  String get homePendingSectionTitle => 'Pending';

  @override
  String get homePendingApprove => 'Approve';

  @override
  String get homePendingSkip => 'Skip once';

  @override
  String homePendingApprovedSnack(String ruleName) {
    return 'Approved — $ruleName';
  }

  @override
  String get homePendingSkippedSnack => 'Skipped this occurrence';

  @override
  String get homePendingLoadError => 'Couldn\'t load pending items.';

  @override
  String homePendingShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get homePendingShowFewer => 'Show fewer';

  @override
  String get approximatelyPrefix => 'approximately';

  @override
  String get convertedTotalLabel => 'total';

  @override
  String get homeSummaryUnconvertedHeader => 'Unconverted';

  @override
  String get chartsPeriodDay => 'Day';

  @override
  String get chartsPeriodWeek => 'Week';

  @override
  String get chartsPeriodMonth => 'Month';

  @override
  String get chartsPeriodYear => 'Year';

  @override
  String get chartsTypeExpense => 'Expense';

  @override
  String get chartsTypeIncome => 'Income';

  @override
  String get chartsDimensionCategory => 'Category';

  @override
  String get chartsDimensionAccount => 'Account';

  @override
  String get chartsDimensionCurrency => 'Currency';

  @override
  String get chartsMixedCurrencies => 'Showing original currency amounts';

  @override
  String get chartsRatesRequired => 'Waiting for exchange rates';

  @override
  String get chartsTotal => 'Total';

  @override
  String get chartsAutoSwitchedToCurrency =>
      'Showing by currency — no exchange rates yet for category view.';

  @override
  String get chartsPieChart => 'Pie chart';

  @override
  String get chartsBarChart => 'Bar chart';

  @override
  String chartsExcludedCurrencies(String codes) {
    return 'Excluded: $codes — no exchange rate yet';
  }

  @override
  String get settingsNewVersionBadge => 'new version';

  @override
  String get settingsNewVersionOpenFailed => 'Could not open the download link';

  @override
  String settingsUpdateConfirmTitle(String version) {
    return 'Update to $version?';
  }

  @override
  String settingsUpdateConfirmBody(String sizeMb) {
    return 'Ledgerly will download about $sizeMb MB and install the update. Keep Ledgerly open until it finishes. Ledgerly closes while the update installs; open it again afterwards.';
  }

  @override
  String get settingsUpdateDownloadAction => 'Download';

  @override
  String settingsUpdateDownloading(int percent) {
    return 'downloading $percent%';
  }

  @override
  String get settingsUpdateInstall => 'install';

  @override
  String get settingsUpdateInstalling => 'installing…';

  @override
  String get settingsUpdatePermissionNeeded =>
      'Allow Ledgerly to install apps, then tap install.';

  @override
  String get settingsUpdateFailedNetwork =>
      'Download failed. Check your connection and try again.';

  @override
  String get settingsUpdateFailedChecksum =>
      'The download was damaged. Try again.';

  @override
  String get settingsUpdateFailedStorage =>
      'Not enough storage for the update.';

  @override
  String get settingsUpdateFailedSignature =>
      'This copy of Ledgerly is signed differently from the release, so it cannot update in place.';

  @override
  String get settingsUpdateFailedGeneric =>
      'The update could not be installed.';

  @override
  String get settingsUpdateOpenInBrowser => 'Open in browser';

  @override
  String get settingsImportCsvTile => 'Import from CSV';

  @override
  String get csvImportTitle => 'Import from CSV';

  @override
  String get csvImportIntro =>
      'Import transactions exported from Fortune City or Ledgerly.';

  @override
  String get csvImportPrivacyNote =>
      'The file is read on this device only. Nothing is uploaded.';

  @override
  String get csvImportChooseFile => 'Choose CSV file';

  @override
  String get csvImportReading => 'Reading file…';

  @override
  String get csvImportErrorNotUtf8 => 'This file is not UTF-8 text.';

  @override
  String get csvImportErrorEmpty => 'This file has no transactions.';

  @override
  String csvImportErrorMissingColumns(String columns) {
    return 'Missing columns: $columns';
  }

  @override
  String get csvImportErrorParse => 'This file could not be read as CSV.';

  @override
  String get csvImportErrorRead => 'This file could not be read.';

  @override
  String get csvImportErrorCommit => 'Import failed. Nothing was imported.';

  @override
  String get csvImportChooseAnother => 'Choose another file';

  @override
  String get csvImportBalanceNote =>
      'Imported transactions change the balances of the accounts they go into.';

  @override
  String get csvImportSectionAccounts => 'Accounts';

  @override
  String get csvImportSectionCategories => 'Categories';

  @override
  String get csvImportSectionSkipped => 'Skipped rows';

  @override
  String csvImportRowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get csvImportAccountNeedsChoice => 'Choose where these go';

  @override
  String get csvImportAccountMatchedByType => 'Matched by account type';

  @override
  String get csvImportNewBadge => 'New';

  @override
  String get csvImportAccountUseExisting => 'Use an existing account';

  @override
  String csvImportAccountArchived(String name) {
    return '$name (archived)';
  }

  @override
  String csvImportAccountCreate(String name, String type) {
    return 'Create account \"$name\" ($type)';
  }

  @override
  String csvImportAccountCreateWithType(String name) {
    return 'Create account type and account \"$name\"';
  }

  @override
  String get csvImportCategoriesExisting => 'Will use existing';

  @override
  String get csvImportCategoriesNew => 'Will be created';

  @override
  String csvImportDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows already exist and will be skipped',
      one: '1 row already exists and will be skipped',
    );
    return '$_temp0';
  }

  @override
  String csvImportInvalidRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invalid rows will be skipped',
      one: '1 invalid row will be skipped',
    );
    return '$_temp0';
  }

  @override
  String get csvImportNothingToImport => 'Nothing new to import';

  @override
  String csvImportRowErrorLine(int line, String reason) {
    return 'Line $line: $reason';
  }

  @override
  String get csvImportReasonColumnCount => 'missing fields';

  @override
  String get csvImportReasonEmptyAccount => 'empty account';

  @override
  String get csvImportReasonEmptyCategory => 'empty category';

  @override
  String get csvImportReasonInvalidAmount => 'invalid amount';

  @override
  String get csvImportReasonZeroAmount => 'amount must be greater than 0';

  @override
  String csvImportReasonUnknownCurrency(String code) {
    return 'unknown currency $code';
  }

  @override
  String get csvImportReasonInvalidDate => 'invalid date';

  @override
  String get csvImportReasonInvalidType => 'invalid type';

  @override
  String csvImportConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count transactions',
      one: 'Import 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get csvImportImporting => 'Importing…';

  @override
  String get csvImportDoneTitle => 'Import complete';

  @override
  String csvImportDoneImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count transactions',
      one: 'Imported 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String csvImportDoneCreated(int accounts, int categories) {
    return 'Created $accounts accounts and $categories categories';
  }

  @override
  String csvImportDoneSkipped(int duplicates, int invalid) {
    return 'Skipped $duplicates duplicates and $invalid invalid rows';
  }

  @override
  String get csvImportDone => 'Done';

  @override
  String get settingsSectionDataManagement => 'Data Management';

  @override
  String get settingsExportDataTile => 'Export data';

  @override
  String get csvExportTitle => 'Export data';

  @override
  String get settingsPendingTransactionsTile => 'Pending transactions';

  @override
  String get settingsPendingTransactionsDotSemantics => 'Waiting for approval';

  @override
  String get pendingTransactionsTitle => 'Pending transactions';

  @override
  String get pendingTransactionsEmpty => 'No pending transactions.';

  @override
  String get csvExportIntro =>
      'Export your transactions to a CSV file. You choose where to save it.';

  @override
  String get csvExportPrivacyNote =>
      'The file is not encrypted. Anyone who has it can read your transactions.';

  @override
  String get csvExportEmpty => 'There are no transactions to export.';

  @override
  String get csvExportRange => 'Date range';

  @override
  String get csvExportFullRange => 'Use full range';

  @override
  String get csvExportButton => 'Export to CSV';

  @override
  String csvExportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exported $count transactions',
      one: 'Exported 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get csvExportFailed => 'Couldn\'t export. Please try again.';

  @override
  String get csvExportNoneInRange =>
      'There are no transactions in this date range.';

  @override
  String get settingsBackupTile => 'Google Drive backup';

  @override
  String get backupTitle => 'Google Drive backup';

  @override
  String get backupIntro =>
      'Back up all your Ledgerly data to your own Google Drive, then restore it on this or another device.';

  @override
  String get backupScopeNote =>
      'Ledgerly can only open its own backup files. It cannot see your other Drive files.';

  @override
  String get backupPrivacyNote =>
      'The backup is not encrypted. It is stored in your Google account, and anyone who can sign in to that account can restore it.';

  @override
  String get backupSectionAccount => 'Google account';

  @override
  String get backupConnect => 'Connect Google account';

  @override
  String get backupReconnectNeeded =>
      'Ledgerly can no longer reach your Google Drive. Reconnect to keep backing up.';

  @override
  String get backupReconnect => 'Reconnect';

  @override
  String get backupDisconnect => 'Disconnect';

  @override
  String get backupDisconnectConfirmTitle => 'Disconnect Google account?';

  @override
  String get backupDisconnectConfirmBody =>
      'Backups stop on this device only. Other devices and the backups in your Google Drive are not affected. To remove Ledgerly\'s access on every device, remove it on your Google Account\'s linked apps page.';

  @override
  String get backupSectionAutomatic => 'Automatic backup';

  @override
  String get backupFrequencyOff => 'Off';

  @override
  String get backupFrequencyDaily => 'Daily';

  @override
  String get backupFrequencyWeekly => 'Weekly';

  @override
  String get backupAutomaticNote =>
      'Automatic backups run while Ledgerly is open.';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupBackingUp => 'Backing up…';

  @override
  String backupLastBackup(String date, String sizeMb) {
    return 'Last backup: $date · $sizeMb MB';
  }

  @override
  String get backupNoBackupYet => 'This device has no backup yet.';

  @override
  String backupTileOverdue(int days) {
    return 'Last backup $days days ago';
  }

  @override
  String get backupSectionList => 'Backups in Google Drive';

  @override
  String get backupListEmpty =>
      'There are no backups in this Google account yet.';

  @override
  String get backupLoadFailed => 'Couldn\'t reach Google Drive.';

  @override
  String get backupRetry => 'Retry';

  @override
  String get backupThisDevice => 'This device';

  @override
  String backupEntryDetails(String platform, String version, String sizeMb) {
    return '$platform · Ledgerly $version · $sizeMb MB';
  }

  @override
  String get backupEntryNeedsUpdate => 'Update Ledgerly to restore this backup';

  @override
  String get backupRestore => 'Restore';

  @override
  String get backupRestoreConfirmTitle => 'Restore this backup?';

  @override
  String backupRestoreConfirmBody(String date) {
    return 'All data on this device will be replaced by the backup from $date. This cannot be undone. Ledgerly restarts when it finishes.';
  }

  @override
  String get backupRestoreOfferTitle => 'Restore from Google Drive?';

  @override
  String backupRestoreOfferBody(String date, String platform, String version) {
    return 'This Google account has a backup from $date ($platform · Ledgerly $version). Restore it? All data on this device will be replaced, and Ledgerly restarts when it finishes.';
  }

  @override
  String get backupRestoring => 'Restoring…';

  @override
  String get backupBusy => 'A backup is running. Try again when it finishes.';

  @override
  String get backupRestoreFailedSnackbar =>
      'Restore failed. Your previous data was kept.';

  @override
  String get backupDeleteConfirmTitle => 'Delete this backup?';

  @override
  String backupDeleteConfirmBody(String date) {
    return 'The backup from $date will be deleted from your Google Drive. This cannot be undone.';
  }

  @override
  String get backupFailedNoNetwork =>
      'No internet connection. Try again when you\'re online.';

  @override
  String get backupFailedStorageFull =>
      'Your Google storage is full. Free up space, then try again.';

  @override
  String get backupFailedNewerSchema =>
      'This backup was made by a newer version of Ledgerly. Update Ledgerly, then try again.';

  @override
  String get backupFailedCorrupt =>
      'The backup file is damaged. Nothing was changed.';

  @override
  String get chartsNetToday => 'Net today';

  @override
  String get chartsNetThisWeek => 'Net this week';

  @override
  String get chartsNetThisMonth => 'Net this month';

  @override
  String get chartsNetThisYear => 'Net this year';

  @override
  String get chartsNetAllTime => 'Net all time';

  @override
  String get chartsCaptionToday => 'Today';

  @override
  String get chartsCaptionThisWeek => 'This week';

  @override
  String get chartsCaptionThisMonth => 'This month';

  @override
  String get chartsCaptionThisYear => 'This year';

  @override
  String get chartsBreakdownExpense => 'Expense breakdown';

  @override
  String get chartsBreakdownIncome => 'Income breakdown';

  @override
  String get chartsTotalExpense => 'Total expense';

  @override
  String get chartsTotalIncome => 'Total income';

  @override
  String chartsAccountExpense(String account) {
    return '$account expense';
  }

  @override
  String chartsAccountIncome(String account) {
    return '$account income';
  }

  @override
  String chartsShareOfExpense(String percent) {
    return '$percent of expense';
  }

  @override
  String chartsShareOfIncome(String percent) {
    return '$percent of income';
  }

  @override
  String chartsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '$count category',
    );
    return '$_temp0';
  }

  @override
  String chartsAccountCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '$count account',
    );
    return '$_temp0';
  }

  @override
  String chartsCurrencyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count currencies',
      one: '$count currency',
    );
    return '$_temp0';
  }

  @override
  String get chartsTrendDailySpending => 'Daily spending';

  @override
  String get chartsTrendMonthlySpending => 'Monthly spending';

  @override
  String get chartsTrendDailyIncome => 'Daily income';

  @override
  String get chartsTrendMonthlyIncome => 'Monthly income';

  @override
  String chartsAvgPerDay(String amount) {
    return 'Avg $amount / day';
  }

  @override
  String chartsAvgPerMonth(String amount) {
    return 'Avg $amount / month';
  }

  @override
  String get analysisSearchHint => 'Search memos';

  @override
  String get analysisSearchOpen => 'Search memos';

  @override
  String get analysisSearchClose => 'Close search';

  @override
  String get chartsAllAccounts => 'All accounts';

  @override
  String chartsAccountFilterLabel(String label) {
    return 'Account filter: $label';
  }

  @override
  String get chartsFilterByAccount => 'Filter by account';

  @override
  String chartsFilterSheetSubtitle(String period) {
    return 'Filters the whole page · $period';
  }

  @override
  String get chartsPeriodAll => 'All';

  @override
  String get chartsAllTime => 'All time';

  @override
  String chartsSeeCategoriesIn(String account) {
    return 'See categories in $account';
  }

  @override
  String chartsClearSliceFilter(String label) {
    return 'Showing $label only. Clear filter';
  }

  @override
  String get chartsCloseTransactions => 'Close transactions';

  @override
  String get chartsEmptyTitleExpense => 'No expense in this period';

  @override
  String get chartsEmptyTitleIncome => 'No income in this period';

  @override
  String chartsEmptyTitleAccountExpense(String account) {
    return 'No expense on $account in this period';
  }

  @override
  String chartsEmptyTitleAccountIncome(String account) {
    return 'No income on $account in this period';
  }

  @override
  String chartsEmptySwitchType(String type) {
    return 'Switch to $type or pick another period.';
  }

  @override
  String get chartsEmptyPickAnother => 'Pick another account or period.';

  @override
  String get chartsPreviousPeriod => 'Previous period';

  @override
  String get chartsNextPeriod => 'Next period';

  @override
  String get chartsPickDay => 'Choose a day';

  @override
  String get chartsPickWeek => 'Choose a week';

  @override
  String get chartsPickMonth => 'Choose a month';

  @override
  String get chartsPickYear => 'Choose a year';

  @override
  String chartsPickerSelected(String period) {
    return 'Selected: $period';
  }

  @override
  String chartsPickerOpenLabel(String title, String period) {
    return '$title. Selected: $period';
  }

  @override
  String get chartsPickerWeekColumn => 'Wk';

  @override
  String chartsPickerWeekNumber(int week) {
    return 'W$week';
  }

  @override
  String chartsPickerWeekRow(int week, String range) {
    return 'Week $week, $range';
  }

  @override
  String chartsPickerChooseMonth(String month) {
    return 'Choose month, showing $month';
  }

  @override
  String chartsPickerChooseYear(String year) {
    return 'Choose year, showing $year';
  }

  @override
  String get chartsPickerPreviousMonth => 'Previous month';

  @override
  String get chartsPickerNextMonth => 'Next month';

  @override
  String get chartsPickerPreviousYear => 'Previous year';

  @override
  String get chartsPickerNextYear => 'Next year';

  @override
  String chartsPickerRecordsStart(String date) {
    return 'Records start $date.';
  }
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get appTitle => 'Ledgerly';

  @override
  String get navHome => '首页';

  @override
  String get navAnalysis => '分析';

  @override
  String get navSettings => '设置';

  @override
  String get commonSave => '保存';

  @override
  String get commonCancel => '取消';

  @override
  String get commonDelete => '删除';

  @override
  String get categoriesArchiveAction => '归档';

  @override
  String get commonUndo => '撤销';

  @override
  String get txDiscardAction => '放弃';

  @override
  String get transactionTypeExpense => '支出';

  @override
  String get transactionTypeIncome => '收入';

  @override
  String get homeEmptyTitle => '暂无交易记录';

  @override
  String get homeEmptyCta => '记录第一笔交易';

  @override
  String get homeFabLabel => '添加交易';

  @override
  String get homeSummaryTodayExpense => '支出';

  @override
  String get homeSummaryTodayIncome => '收入';

  @override
  String get homeSummaryMonthNet => '本月净额';

  @override
  String get homeSummaryDayNet => '当日净额';

  @override
  String homeSummaryRatioLabel(int incomePercent, int expensePercent) {
    return '收入占 $incomePercent%，支出占 $expensePercent%';
  }

  @override
  String get errorSnackbarGeneric => '出错了，请重试。';

  @override
  String get categoryFood => '食物';

  @override
  String get categoryDrinks => '饮品';

  @override
  String get categoryTransportation => '交通';

  @override
  String get categoryShopping => '消费';

  @override
  String get categoryHousing => '居家';

  @override
  String get categoryEntertainment => '娱乐';

  @override
  String get categoryMedical => '医药';

  @override
  String get categoryEducation => '教育';

  @override
  String get categoryPersonal => '个人';

  @override
  String get categoryTravel => '旅游';

  @override
  String get categoryThreeC => '3C';

  @override
  String get categoryMiscellaneous => '杂项';

  @override
  String get categoryOther => '其他';

  @override
  String get categoryInvestment => '理财';

  @override
  String get categoryIncomeSalary => '工资';

  @override
  String get categoryIncomeFreelance => '自由职业';

  @override
  String get categoryIncomeInvestment => '投资';

  @override
  String get categoryIncomeGift => '馈赠';

  @override
  String get categoryIncomeOther => '其他收入';

  @override
  String get accountTypeCash => '现金';

  @override
  String get accountTypeInvestment => '投资';

  @override
  String get splashEnter => '进入';

  @override
  String get splashSetStartDate => '设置起始日期';

  @override
  String get splashDayCountLabel => '天';

  @override
  String get settingsSplashSection => '启动页';

  @override
  String get settingsSplashEnabled => '显示启动页';

  @override
  String get settingsSplashStartDate => '起始日期';

  @override
  String get settingsSplashDisplayText => '显示文字';

  @override
  String get settingsSplashButtonLabel => '按钮文字';

  @override
  String get settingsSplashPreviewCta => '预览启动页';

  @override
  String get categoriesManageTitle => '管理分类';

  @override
  String get categoriesAddCta => '添加分类';

  @override
  String get categoriesSectionExpense => '支出';

  @override
  String get categoriesSectionIncome => '收入';

  @override
  String get categoriesFormNameLabel => '名称';

  @override
  String get categoriesFormIconLabel => '图标';

  @override
  String get categoriesFormColorLabel => '颜色';

  @override
  String get categoriesFormTypeLabel => '类型';

  @override
  String get categoriesFormTypeLockedHint => '使用后类型无法更改';

  @override
  String get categoriesArchiveUndoSnackbar => '已归档分类';

  @override
  String get categoriesDeleteConfirmTitle => '要删除分类吗？';

  @override
  String get categoriesDeleteConfirmBody => '此操作无法撤销。';

  @override
  String get categoriesDeleteInUseError => '此分类仍在使用中，无法删除。';

  @override
  String get categoriesArchiveRecurringRuleError => '有启用中的周期性交易使用此分类，无法归档。';

  @override
  String get categoriesPickerTitleExpense => '选择支出分类';

  @override
  String get categoriesPickerTitleIncome => '选择收入分类';

  @override
  String get categoriesPickerEmptyCta => '暂无分类 — 创建一个';

  @override
  String get accountsArchivedSectionLabel => '已归档';

  @override
  String get accountsSetDefaultAction => '设为默认';

  @override
  String get accountsDefaultBadge => '默认';

  @override
  String get accountsArchiveAction => '归档';

  @override
  String get accountsDeleteAction => '删除';

  @override
  String get accountsArchiveUndoSnackbar => '已归档账户';

  @override
  String get accountsDeleteConfirmTitle => '要删除账户吗？';

  @override
  String get accountsDeleteConfirmBody => '此操作无法撤销。';

  @override
  String get accountsArchiveLastActiveBlocked => '无法归档唯一使用中的账户';

  @override
  String get accountsDeleteDefaultBlockedTitle => '请先更改默认账户';

  @override
  String get accountsDeleteDefaultBlockedBody => '删除前请先选择其他默认账户。';

  @override
  String get accountsArchiveRecurringRuleError => '有启用中的周期性交易使用此账户，无法归档。';

  @override
  String get accountsDeleteInUseError => '此账户仍在使用中，无法删除。';

  @override
  String get accountsFormAddTitle => '新账户';

  @override
  String get accountsFormEditTitle => '编辑账户';

  @override
  String get accountsFormName => '名称';

  @override
  String get accountsFormType => '账户类型';

  @override
  String get accountsFormCurrency => '币种';

  @override
  String get accountsFormOpeningBalance => '期初余额';

  @override
  String get accountsFormIcon => '图标';

  @override
  String get accountsFormColor => '颜色';

  @override
  String get accountsFormPickType => '选择账户类型';

  @override
  String get accountsFormPickCurrency => '选择币种';

  @override
  String get accountsFormNotFound => '此账户已不存在。';

  @override
  String get accountFormCurrencyLockedError => '此账户已有交易或启用中的周期性交易使用，无法更改币种。';

  @override
  String get accountsTypePickerTitle => '选择账户类型';

  @override
  String get accountsTypeCreateInlineCta => '创建新的账户类型';

  @override
  String get accountsTypeFormTitle => '新账户类型';

  @override
  String get accountsTypeFormName => '名称';

  @override
  String get accountsTypeFormDefaultCurrency => '默认币种';

  @override
  String get accountsCurrencyPickerTitle => '选择币种';

  @override
  String get settingsSectionAppearance => '外观';

  @override
  String get settingsSectionGeneral => '常规';

  @override
  String get settingsThemeLabel => '主题';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsLanguageLabel => '语言';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageZhTw => '繁體中文';

  @override
  String get settingsLanguageZhCn => '简体中文';

  @override
  String get settingsDefaultCurrencyLabel => '默认币种';

  @override
  String get settingsDefaultCurrencyPickerTitle => '选择默认币种';

  @override
  String get settingsManageCategories => '管理分类';

  @override
  String settingsSplashDisplayTextHint(String dateToken, String daysToken) {
    return '可使用 $dateToken 与 $daysToken 作为变量';
  }

  @override
  String get txAddTitle => '新增交易';

  @override
  String get txEditTitle => '编辑交易';

  @override
  String get txCategoryLabel => '分类';

  @override
  String get txCategoryEmpty => '选择分类';

  @override
  String get txAccountLabel => '账户';

  @override
  String get txAccountEmpty => '目前没有可用账户——请先创建一个';

  @override
  String get txAccountPickerTitle => '选择账户';

  @override
  String get txDateLabel => '日期';

  @override
  String get txMemoLabel => '备注';

  @override
  String get txMemoSuggestionsMore => '更多';

  @override
  String get txMemoPickerTitle => '备注';

  @override
  String get txAmountRequired => '请输入金额';

  @override
  String get txCreateAccountCta => '创建账户';

  @override
  String get txTransactionNotFound => '找不到此笔交易';

  @override
  String get txSaveFailedSnackbar => '保存失败,请再试一次。';

  @override
  String get txDeleteFailedSnackbar => '删除失败,请再试一次。';

  @override
  String get txDeleteConfirmTitle => '要删除这笔交易吗?';

  @override
  String get txDeleteConfirmBody => '此交易将永久移除,且无法撤销。';

  @override
  String get txDiscardConfirmTitle => '舍弃编辑?';

  @override
  String get txDiscardConfirmBody => '尚未保存的更改将会丢失。';

  @override
  String get txCurrencyChangeConfirmTitle => '切换币种?';

  @override
  String get txCurrencyChangeConfirmBody => '切换此账户将更改货币。当前金额或计算结果将被清除。';

  @override
  String get txKeypadClear => '清除金额';

  @override
  String get txKeypadBackspace => '退格';

  @override
  String get txKeypadAdd => '加';

  @override
  String get txKeypadSubtract => '减';

  @override
  String get txKeypadMultiply => '乘';

  @override
  String get txKeypadDivide => '除';

  @override
  String get txKeypadEquals => '等于';

  @override
  String get txKeypadPercent => '百分比';

  @override
  String get homeEmptyDayMessage => '无交易';

  @override
  String get homeJumpToToday => '跳至今天';

  @override
  String get homeDeleteUndoSnackbar => '交易已删除';

  @override
  String get homeDayLabelToday => '今天';

  @override
  String get homeDayNavPrevLabel => '前一天';

  @override
  String get homeDayNavNextLabel => '后一天';

  @override
  String get txCurrencyLabel => '币种';

  @override
  String get txCurrencyPickerTitle => '选择币种';

  @override
  String get txCurrencySearchHint => '搜索币种';

  @override
  String get txCurrencyChangeConfirmAction => '更换并清除';

  @override
  String txAmountPlaceholderInCurrency(String code) {
    return '输入 $code 金额';
  }

  @override
  String get txCurrencyPickerNoResults => '未找到币种';

  @override
  String get txCurrencyPickerChangeConfirmBody => '更改货币将清除当前金额或计算结果。';

  @override
  String accountsBalanceMore(int count) {
    return '+$count 个更多';
  }

  @override
  String get shoppingListScreenTitle => '购物清单';

  @override
  String get shoppingListDeleteUndoSnackbar => '草稿已删除';

  @override
  String get shoppingListDeleteAction => '删除';

  @override
  String get shoppingListScreenEmptyBody => '暂无待支出';

  @override
  String get shoppingListScreenEmptyCta => '加入购物清单';

  @override
  String get shoppingListScreenRetry => '重试';

  @override
  String get currencyUsd => '美元';

  @override
  String get currencyEur => '欧元';

  @override
  String get currencyJpy => '日元';

  @override
  String get currencyTwd => '新台币';

  @override
  String get currencyCny => '人民币';

  @override
  String get currencyHkd => '港元';

  @override
  String get currencyGbp => '英镑';

  @override
  String get currencyCad => '加拿大元';

  @override
  String get currencySgd => '新加坡元';

  @override
  String get currencyAud => '澳元';

  @override
  String get currencyNzd => '新西兰元';

  @override
  String get shoppingListEditDraftTitle => '编辑草稿';

  @override
  String get shoppingListAddToListAction => '加入购物清单';

  @override
  String get shoppingListSaveDraftAction => '保存草稿';

  @override
  String get shoppingListSaveToTransactionAction => '保存为交易';

  @override
  String get shoppingListArchivedAccountWarning => '账户已存档——转换前请先更换';

  @override
  String get shoppingListArchivedCategoryWarning => '类别已存档——转换前请先更换';

  @override
  String get shoppingListSaveFailedSnackbar => '草稿保存失败';

  @override
  String get shoppingListConvertFailedSnackbar => '草稿转换失败';

  @override
  String get shoppingListDraftNotFoundSnackbar => '找不到草稿';

  @override
  String get shoppingListSavedDraftSnackbar => '草稿已保存';

  @override
  String get shoppingListConvertedSnackbar => '草稿已转换为交易';

  @override
  String get manageAccountsTitle => '管理账户';

  @override
  String get manageAccountsCreateCta => '创建账户';

  @override
  String manageAccountsSetDefaultSuccess(String name) {
    return '$name 已设为默认账户。';
  }

  @override
  String get manageAccountsSetDefaultFailed => '无法更改默认账户，请重试。';

  @override
  String get manageAccountsLoadError => '无法加载账户。';

  @override
  String manageAccountsTileSubtitleMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' +$count 个',
      one: ' +1 个',
    );
    return '$_temp0';
  }

  @override
  String get manageAccountsTileSubtitleAddCta => '添加账户';

  @override
  String get manageAccountsBodyEmpty => '还没有账户，创建一个开始吧。';

  @override
  String get analysisTitle => '分析';

  @override
  String get analysisSearchPrompt => '搜索备注以查找交易';

  @override
  String get analysisNoResults => '未找到交易记录';

  @override
  String analysisTransactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 笔交易';
  }

  @override
  String get analysisSearchTotal => '总计';

  @override
  String get analysisErrorMessage => '搜索时发生错误';

  @override
  String get analysisDrilldownEmpty => '此期间没有交易';

  @override
  String analysisDrilldownShowMore(int count) {
    return '再显示 $count 项';
  }

  @override
  String get analysisRatesStale => '使用上次获取的汇率';

  @override
  String get settingsRecurringTile => '周期性交易';

  @override
  String get recurringRulesTitle => '周期性交易';

  @override
  String get recurringEmptyHeading => '还没有周期性规则';

  @override
  String get recurringEmptyBody =>
      '为房租、订阅或任何重复的支出设置一条规则，Ledgerly 会在到期日为你创建一笔待处理交易。';

  @override
  String get recurringEmptyCta => '创建规则';

  @override
  String get recurringFabNew => '新规则';

  @override
  String get recurringRulesLoadError => '无法加载规则。';

  @override
  String get recurringRulesLoadRetry => '重试';

  @override
  String recurringTileNextDue(String date) {
    return '下次：$date';
  }

  @override
  String get recurringTilePaused => '已暂停';

  @override
  String get recurringSwipePause => '暂停';

  @override
  String get recurringSwipeResume => '继续';

  @override
  String get recurringSwipeDelete => '删除';

  @override
  String recurringPausedSnack(String ruleName) {
    return '已暂停 — $ruleName';
  }

  @override
  String recurringResumedSnack(String ruleName, String date) {
    return '已恢复 — $ruleName，下次到期 $date。暂停期间错过的周期不会补生成。';
  }

  @override
  String get recurringDeletedSnack => '规则已删除';

  @override
  String get recurringFormCreateTitle => '新规则';

  @override
  String get recurringFormEditTitle => '编辑规则';

  @override
  String get recurringFormNamePlaceholder => '规则名称';

  @override
  String get recurringFrequencyDaily => '每日';

  @override
  String get recurringFrequencyWeekly => '每周';

  @override
  String get recurringFrequencyMonthly => '每月';

  @override
  String get recurringFrequencyYearly => '每年';

  @override
  String get recurringDailyHelper => '从今天起每天生成一笔待处理交易。';

  @override
  String get recurringDayOfMonthHint => '如果该月较短，规则会使用该月最后一天。';

  @override
  String get recurringFieldRequired => '必填';

  @override
  String get recurringSaveCreate => '创建';

  @override
  String get recurringSaveUpdate => '保存';

  @override
  String get recurringSavedCreate => '规则已创建';

  @override
  String get recurringSavedUpdate => '规则已更新';

  @override
  String get recurringDeleteRule => '删除规则';

  @override
  String get recurringDeleteConfirm => '删除此规则？已生成的待处理项目仍会保留在「待处理交易」中。';

  @override
  String recurringEditWillNotAffectPending(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    return '此规则目前有 $countString 笔待处理项目，以下编辑不会更改它们 — 请在主屏审核或跳过。';
  }

  @override
  String get recurringRuleHasError => '此规则上次同步时出现问题。';

  @override
  String get recurringSavedButGenerationFailed =>
      '已保存 — 但首次执行遇到问题，我们会在下次启动时重试。';

  @override
  String get homePendingSectionTitle => '待处理';

  @override
  String get homePendingApprove => '批准';

  @override
  String get homePendingSkip => '跳过此次';

  @override
  String homePendingApprovedSnack(String ruleName) {
    return '已批准 — $ruleName';
  }

  @override
  String get homePendingSkippedSnack => '已跳过此次';

  @override
  String get homePendingLoadError => '无法加载待处理项目。';

  @override
  String homePendingShowMore(int count) {
    return '再显示 $count 项';
  }

  @override
  String get homePendingShowFewer => '显示更少';

  @override
  String get approximatelyPrefix => '约';

  @override
  String get convertedTotalLabel => '总计';

  @override
  String get homeSummaryUnconvertedHeader => '未换算';

  @override
  String get chartsPeriodDay => '日';

  @override
  String get chartsPeriodWeek => '周';

  @override
  String get chartsPeriodMonth => '月';

  @override
  String get chartsPeriodYear => '年';

  @override
  String get chartsTypeExpense => '支出';

  @override
  String get chartsTypeIncome => '收入';

  @override
  String get chartsDimensionCategory => '类别';

  @override
  String get chartsDimensionAccount => '账户';

  @override
  String get chartsDimensionCurrency => '币种';

  @override
  String get chartsMixedCurrencies => '显示原始币种金额';

  @override
  String get chartsRatesRequired => '等待汇率数据';

  @override
  String get chartsTotal => '总计';

  @override
  String get chartsAutoSwitchedToCurrency => '改用币种视图 — 类别视图所需的汇率尚未就绪。';

  @override
  String get chartsPieChart => '饼图';

  @override
  String get chartsBarChart => '条形图';

  @override
  String chartsExcludedCurrencies(String codes) {
    return '已排除：$codes — 汇率尚未就绪';
  }

  @override
  String get settingsNewVersionBadge => '新版本';

  @override
  String get settingsNewVersionOpenFailed => '无法打开下载链接';

  @override
  String settingsUpdateConfirmTitle(String version) {
    return '更新至 $version？';
  }

  @override
  String settingsUpdateConfirmBody(String sizeMb) {
    return 'Ledgerly 将下载约 $sizeMb MB 并安装更新。完成前请保持 Ledgerly 开启。安装更新时 Ledgerly 会关闭，之后请重新打开。';
  }

  @override
  String get settingsUpdateDownloadAction => '下载';

  @override
  String settingsUpdateDownloading(int percent) {
    return '下载中 $percent%';
  }

  @override
  String get settingsUpdateInstall => '安装';

  @override
  String get settingsUpdateInstalling => '安装中…';

  @override
  String get settingsUpdatePermissionNeeded => '请允许 Ledgerly 安装应用，然后点按「安装」。';

  @override
  String get settingsUpdateFailedNetwork => '下载失败，请检查网络后重试。';

  @override
  String get settingsUpdateFailedChecksum => '下载的文件已损坏，请重试。';

  @override
  String get settingsUpdateFailedStorage => '存储空间不足，无法更新。';

  @override
  String get settingsUpdateFailedSignature => '此 Ledgerly 的签名与正式版本不同，无法直接更新。';

  @override
  String get settingsUpdateFailedGeneric => '无法安装更新。';

  @override
  String get settingsUpdateOpenInBrowser => '在浏览器中打开';

  @override
  String get settingsImportCsvTile => '从 CSV 导入';

  @override
  String get csvImportTitle => '从 CSV 导入';

  @override
  String get csvImportIntro => '导入从记账城市或 Ledgerly 导出的交易。';

  @override
  String get csvImportPrivacyNote => '文件只会在此设备上读取，不会上传。';

  @override
  String get csvImportChooseFile => '选择 CSV 文件';

  @override
  String get csvImportReading => '正在读取文件…';

  @override
  String get csvImportErrorNotUtf8 => '此文件不是 UTF-8 文本。';

  @override
  String get csvImportErrorEmpty => '此文件没有任何交易。';

  @override
  String csvImportErrorMissingColumns(String columns) {
    return '缺少列：$columns';
  }

  @override
  String get csvImportErrorParse => '无法以 CSV 格式读取此文件。';

  @override
  String get csvImportErrorRead => '无法读取此文件。';

  @override
  String get csvImportErrorCommit => '导入失败，未导入任何数据。';

  @override
  String get csvImportChooseAnother => '选择其他文件';

  @override
  String get csvImportBalanceNote => '导入的交易会改变所属账户的余额。';

  @override
  String get csvImportSectionAccounts => '账户';

  @override
  String get csvImportSectionCategories => '类别';

  @override
  String get csvImportSectionSkipped => '跳过的行';

  @override
  String csvImportRowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '$_temp0';
  }

  @override
  String get csvImportAccountNeedsChoice => '请选择导入位置';

  @override
  String get csvImportAccountMatchedByType => '按账户类型匹配';

  @override
  String get csvImportNewBadge => '新建';

  @override
  String get csvImportAccountUseExisting => '使用现有账户';

  @override
  String csvImportAccountArchived(String name) {
    return '$name（已归档）';
  }

  @override
  String csvImportAccountCreate(String name, String type) {
    return '创建账户“$name”（$type）';
  }

  @override
  String csvImportAccountCreateWithType(String name) {
    return '创建账户类型及账户“$name”';
  }

  @override
  String get csvImportCategoriesExisting => '使用现有类别';

  @override
  String get csvImportCategoriesNew => '将会创建';

  @override
  String csvImportDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔已存在，将跳过',
    );
    return '$_temp0';
  }

  @override
  String csvImportInvalidRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔无效数据将跳过',
    );
    return '$_temp0';
  }

  @override
  String get csvImportNothingToImport => '没有新数据可导入';

  @override
  String csvImportRowErrorLine(int line, String reason) {
    return '第 $line 行：$reason';
  }

  @override
  String get csvImportReasonColumnCount => '字段不足';

  @override
  String get csvImportReasonEmptyAccount => '账户为空';

  @override
  String get csvImportReasonEmptyCategory => '类别为空';

  @override
  String get csvImportReasonInvalidAmount => '金额无效';

  @override
  String get csvImportReasonZeroAmount => '金额必须大于 0';

  @override
  String csvImportReasonUnknownCurrency(String code) {
    return '不支持的货币 $code';
  }

  @override
  String get csvImportReasonInvalidDate => '日期无效';

  @override
  String get csvImportReasonInvalidType => '类型无效';

  @override
  String csvImportConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '导入 $count 笔交易',
    );
    return '$_temp0';
  }

  @override
  String get csvImportImporting => '正在导入…';

  @override
  String get csvImportDoneTitle => '导入完成';

  @override
  String csvImportDoneImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 $count 笔交易',
    );
    return '$_temp0';
  }

  @override
  String csvImportDoneCreated(int accounts, int categories) {
    return '已创建 $accounts 个账户及 $categories 个类别';
  }

  @override
  String csvImportDoneSkipped(int duplicates, int invalid) {
    return '已跳过 $duplicates 笔重复及 $invalid 笔无效数据';
  }

  @override
  String get csvImportDone => '完成';

  @override
  String get settingsSectionDataManagement => '数据管理';

  @override
  String get settingsExportDataTile => '导出数据';

  @override
  String get csvExportTitle => '导出数据';

  @override
  String get settingsPendingTransactionsTile => '待处理交易';

  @override
  String get settingsPendingTransactionsDotSemantics => '等待批准';

  @override
  String get pendingTransactionsTitle => '待处理交易';

  @override
  String get pendingTransactionsEmpty => '没有待处理交易。';

  @override
  String get csvExportIntro => '将交易导出为 CSV 文件，并选择保存位置。';

  @override
  String get csvExportPrivacyNote => '文件未加密，任何拿到文件的人都能读取你的交易。';

  @override
  String get csvExportEmpty => '没有可导出的交易。';

  @override
  String get csvExportRange => '日期范围';

  @override
  String get csvExportFullRange => '使用全部期间';

  @override
  String get csvExportButton => '导出为 CSV';

  @override
  String csvExportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导出 $count 笔交易',
    );
    return '$_temp0';
  }

  @override
  String get csvExportFailed => '无法导出，请重试。';

  @override
  String get csvExportNoneInRange => '此日期范围内没有交易。';

  @override
  String get settingsBackupTile => 'Google 云端硬盘备份';

  @override
  String get backupTitle => 'Google 云端硬盘备份';

  @override
  String get backupIntro =>
      '将所有 Ledgerly 数据备份到你自己的 Google 云端硬盘，之后可在此设备或其他设备上恢复。';

  @override
  String get backupScopeNote => 'Ledgerly 只能打开自己的备份文件，看不到你在云端硬盘中的其他文件。';

  @override
  String get backupPrivacyNote => '备份未加密，会保存在你的 Google 账号中，任何能登录该账号的人都能恢复它。';

  @override
  String get backupSectionAccount => 'Google 账号';

  @override
  String get backupConnect => '关联 Google 账号';

  @override
  String get backupReconnectNeeded =>
      'Ledgerly 已无法访问你的 Google 云端硬盘，请重新关联以继续备份。';

  @override
  String get backupReconnect => '重新关联';

  @override
  String get backupDisconnect => '断开关联';

  @override
  String get backupDisconnectConfirmTitle => '要断开关联 Google 账号吗？';

  @override
  String get backupDisconnectConfirmBody =>
      '只有此设备会停止备份，其他设备和 Google 云端硬盘中的备份都不受影响。若要取消 Ledgerly 在所有设备上的访问权限，请在 Google 账号的“关联的应用”页面中移除 Ledgerly。';

  @override
  String get backupSectionAutomatic => '自动备份';

  @override
  String get backupFrequencyOff => '关闭';

  @override
  String get backupFrequencyDaily => '每日';

  @override
  String get backupFrequencyWeekly => '每周';

  @override
  String get backupAutomaticNote => '自动备份只会在 Ledgerly 打开时运行。';

  @override
  String get backupNow => '立即备份';

  @override
  String get backupBackingUp => '正在备份…';

  @override
  String backupLastBackup(String date, String sizeMb) {
    return '上次备份：$date · $sizeMb MB';
  }

  @override
  String get backupNoBackupYet => '此设备尚未备份。';

  @override
  String backupTileOverdue(int days) {
    return '上次备份：$days 天前';
  }

  @override
  String get backupSectionList => 'Google 云端硬盘中的备份';

  @override
  String get backupListEmpty => '此 Google 账号中还没有备份。';

  @override
  String get backupLoadFailed => '无法连接到 Google 云端硬盘。';

  @override
  String get backupRetry => '重试';

  @override
  String get backupThisDevice => '此设备';

  @override
  String backupEntryDetails(String platform, String version, String sizeMb) {
    return '$platform · Ledgerly $version · $sizeMb MB';
  }

  @override
  String get backupEntryNeedsUpdate => '更新 Ledgerly 后才能恢复此备份';

  @override
  String get backupRestore => '恢复';

  @override
  String get backupRestoreConfirmTitle => '要恢复此备份吗？';

  @override
  String backupRestoreConfirmBody(String date) {
    return '此设备上的所有数据都将被 $date 的备份替换，此操作无法撤销。完成后 Ledgerly 会重新启动。';
  }

  @override
  String get backupRestoreOfferTitle => '要从 Google 云端硬盘恢复吗？';

  @override
  String backupRestoreOfferBody(String date, String platform, String version) {
    return '此 Google 账号中有一份 $date 的备份（$platform · Ledgerly $version），要恢复吗？此设备上的所有数据都将被替换，完成后 Ledgerly 会重新启动。';
  }

  @override
  String get backupRestoring => '正在恢复…';

  @override
  String get backupBusy => '正在备份，完成后请再试一次。';

  @override
  String get backupRestoreFailedSnackbar => '恢复失败，已保留之前的数据。';

  @override
  String get backupDeleteConfirmTitle => '要删除此备份吗？';

  @override
  String backupDeleteConfirmBody(String date) {
    return '$date 的备份将从你的 Google 云端硬盘中删除，此操作无法撤销。';
  }

  @override
  String get backupFailedNoNetwork => '没有网络连接，请联网后重试。';

  @override
  String get backupFailedStorageFull => '你的 Google 存储空间已满，请释放空间后重试。';

  @override
  String get backupFailedNewerSchema =>
      '此备份由较新版本的 Ledgerly 创建，请更新 Ledgerly 后重试。';

  @override
  String get backupFailedCorrupt => '备份文件已损坏，未做任何更改。';

  @override
  String get chartsNetToday => '今日净额';

  @override
  String get chartsNetThisWeek => '本周净额';

  @override
  String get chartsNetThisMonth => '本月净额';

  @override
  String get chartsNetThisYear => '今年净额';

  @override
  String get chartsNetAllTime => '累计净额';

  @override
  String get chartsCaptionToday => '今天';

  @override
  String get chartsCaptionThisWeek => '本周';

  @override
  String get chartsCaptionThisMonth => '本月';

  @override
  String get chartsCaptionThisYear => '今年';

  @override
  String get chartsBreakdownExpense => '支出分布';

  @override
  String get chartsBreakdownIncome => '收入分布';

  @override
  String get chartsTotalExpense => '总支出';

  @override
  String get chartsTotalIncome => '总收入';

  @override
  String chartsAccountExpense(String account) {
    return '$account 支出';
  }

  @override
  String chartsAccountIncome(String account) {
    return '$account 收入';
  }

  @override
  String chartsShareOfExpense(String percent) {
    return '占支出 $percent';
  }

  @override
  String chartsShareOfIncome(String percent) {
    return '占收入 $percent';
  }

  @override
  String chartsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个类别',
    );
    return '$_temp0';
  }

  @override
  String chartsAccountCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个账户',
    );
    return '$_temp0';
  }

  @override
  String chartsCurrencyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个币种',
    );
    return '$_temp0';
  }

  @override
  String get chartsTrendDailySpending => '每日支出';

  @override
  String get chartsTrendMonthlySpending => '每月支出';

  @override
  String get chartsTrendDailyIncome => '每日收入';

  @override
  String get chartsTrendMonthlyIncome => '每月收入';

  @override
  String chartsAvgPerDay(String amount) {
    return '平均每日 $amount';
  }

  @override
  String chartsAvgPerMonth(String amount) {
    return '平均每月 $amount';
  }

  @override
  String get analysisSearchHint => '搜索备注';

  @override
  String get analysisSearchOpen => '搜索备注';

  @override
  String get analysisSearchClose => '关闭搜索';

  @override
  String get chartsAllAccounts => '所有账户';

  @override
  String chartsAccountFilterLabel(String label) {
    return '账户筛选：$label';
  }

  @override
  String get chartsFilterByAccount => '按账户筛选';

  @override
  String chartsFilterSheetSubtitle(String period) {
    return '应用到整个页面 · $period';
  }

  @override
  String get chartsPeriodAll => '全部';

  @override
  String get chartsAllTime => '全部时间';

  @override
  String chartsSeeCategoriesIn(String account) {
    return '查看 $account 的类别';
  }

  @override
  String chartsClearSliceFilter(String label) {
    return '只显示 $label，清除筛选';
  }

  @override
  String get chartsCloseTransactions => '关闭交易列表';

  @override
  String get chartsEmptyTitleExpense => '此期间没有支出';

  @override
  String get chartsEmptyTitleIncome => '此期间没有收入';

  @override
  String chartsEmptyTitleAccountExpense(String account) {
    return '$account 此期间没有支出';
  }

  @override
  String chartsEmptyTitleAccountIncome(String account) {
    return '$account 此期间没有收入';
  }

  @override
  String chartsEmptySwitchType(String type) {
    return '切换到$type或选择其他期间。';
  }

  @override
  String get chartsEmptyPickAnother => '请选择其他账户或期间。';

  @override
  String get chartsPreviousPeriod => '上一个期间';

  @override
  String get chartsNextPeriod => '下一个期间';

  @override
  String get chartsPickDay => '选择日期';

  @override
  String get chartsPickWeek => '选择周';

  @override
  String get chartsPickMonth => '选择月份';

  @override
  String get chartsPickYear => '选择年份';

  @override
  String chartsPickerSelected(String period) {
    return '已选：$period';
  }

  @override
  String chartsPickerOpenLabel(String title, String period) {
    return '$title，已选：$period';
  }

  @override
  String get chartsPickerWeekColumn => '周';

  @override
  String chartsPickerWeekNumber(int week) {
    return '$week周';
  }

  @override
  String chartsPickerWeekRow(int week, String range) {
    return '第 $week 周，$range';
  }

  @override
  String chartsPickerChooseMonth(String month) {
    return '选择月份，当前为 $month';
  }

  @override
  String chartsPickerChooseYear(String year) {
    return '选择年份，当前为 $year';
  }

  @override
  String get chartsPickerPreviousMonth => '上个月';

  @override
  String get chartsPickerNextMonth => '下个月';

  @override
  String get chartsPickerPreviousYear => '上一年';

  @override
  String get chartsPickerNextYear => '下一年';

  @override
  String chartsPickerRecordsStart(String date) {
    return '记录始于 $date。';
  }
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appTitle => 'Ledgerly';

  @override
  String get navHome => '首頁';

  @override
  String get navAnalysis => '分析';

  @override
  String get navSettings => '設定';

  @override
  String get commonSave => '儲存';

  @override
  String get commonCancel => '取消';

  @override
  String get commonDelete => '刪除';

  @override
  String get categoriesArchiveAction => '封存';

  @override
  String get commonUndo => '復原';

  @override
  String get txDiscardAction => '捨棄';

  @override
  String get transactionTypeExpense => '支出';

  @override
  String get transactionTypeIncome => '收入';

  @override
  String get homeEmptyTitle => '尚無交易紀錄';

  @override
  String get homeEmptyCta => '記錄第一筆交易';

  @override
  String get homeFabLabel => '新增交易';

  @override
  String get homeSummaryTodayExpense => '支出';

  @override
  String get homeSummaryTodayIncome => '收入';

  @override
  String get homeSummaryMonthNet => '本月淨額';

  @override
  String get homeSummaryDayNet => '當日淨額';

  @override
  String homeSummaryRatioLabel(int incomePercent, int expensePercent) {
    return '收入佔 $incomePercent%，支出佔 $expensePercent%';
  }

  @override
  String get errorSnackbarGeneric => '發生錯誤，請再試一次。';

  @override
  String get categoryFood => '食物';

  @override
  String get categoryDrinks => '飲品';

  @override
  String get categoryTransportation => '交通';

  @override
  String get categoryShopping => '消費';

  @override
  String get categoryHousing => '居家';

  @override
  String get categoryEntertainment => '娛樂';

  @override
  String get categoryMedical => '醫藥';

  @override
  String get categoryEducation => '教育';

  @override
  String get categoryPersonal => '個人';

  @override
  String get categoryTravel => '旅遊';

  @override
  String get categoryThreeC => '3C';

  @override
  String get categoryMiscellaneous => '雜項';

  @override
  String get categoryOther => '其他';

  @override
  String get categoryInvestment => '理財';

  @override
  String get categoryIncomeSalary => '薪資';

  @override
  String get categoryIncomeFreelance => '接案';

  @override
  String get categoryIncomeInvestment => '投資';

  @override
  String get categoryIncomeGift => '餽贈';

  @override
  String get categoryIncomeOther => '其他收入';

  @override
  String get accountTypeCash => '現金';

  @override
  String get accountTypeInvestment => '投資';

  @override
  String get splashEnter => '進入';

  @override
  String get splashSetStartDate => '設定起始日期';

  @override
  String get splashDayCountLabel => '天';

  @override
  String get settingsSplashSection => '啟動畫面';

  @override
  String get settingsSplashEnabled => '顯示啟動畫面';

  @override
  String get settingsSplashStartDate => '起始日期';

  @override
  String get settingsSplashDisplayText => '顯示文字';

  @override
  String get settingsSplashButtonLabel => '按鈕文字';

  @override
  String get settingsSplashPreviewCta => '預覽啟動畫面';

  @override
  String get categoriesManageTitle => '管理分類';

  @override
  String get categoriesAddCta => '新增分類';

  @override
  String get categoriesSectionExpense => '支出';

  @override
  String get categoriesSectionIncome => '收入';

  @override
  String get categoriesFormNameLabel => '名稱';

  @override
  String get categoriesFormIconLabel => '圖示';

  @override
  String get categoriesFormColorLabel => '顏色';

  @override
  String get categoriesFormTypeLabel => '類型';

  @override
  String get categoriesFormTypeLockedHint => '使用後類型無法變更';

  @override
  String get categoriesArchiveUndoSnackbar => '已封存分類';

  @override
  String get categoriesDeleteConfirmTitle => '要刪除分類嗎？';

  @override
  String get categoriesDeleteConfirmBody => '此操作無法復原。';

  @override
  String get categoriesDeleteInUseError => '此分類仍在使用中，無法刪除。';

  @override
  String get categoriesArchiveRecurringRuleError => '有啟用中的週期性交易使用此分類，無法封存。';

  @override
  String get categoriesPickerTitleExpense => '選擇支出分類';

  @override
  String get categoriesPickerTitleIncome => '選擇收入分類';

  @override
  String get categoriesPickerEmptyCta => '尚無分類 — 建立一個';

  @override
  String get accountsArchivedSectionLabel => '已封存';

  @override
  String get accountsSetDefaultAction => '設為預設';

  @override
  String get accountsDefaultBadge => '預設';

  @override
  String get accountsArchiveAction => '封存';

  @override
  String get accountsDeleteAction => '刪除';

  @override
  String get accountsArchiveUndoSnackbar => '已封存帳戶';

  @override
  String get accountsDeleteConfirmTitle => '要刪除帳戶嗎？';

  @override
  String get accountsDeleteConfirmBody => '此操作無法復原。';

  @override
  String get accountsArchiveLastActiveBlocked => '無法封存唯一的使用中帳戶';

  @override
  String get accountsDeleteDefaultBlockedTitle => '請先變更預設帳戶';

  @override
  String get accountsDeleteDefaultBlockedBody => '刪除前請先選擇其他預設帳戶。';

  @override
  String get accountsArchiveRecurringRuleError => '有啟用中的週期性交易使用此帳戶，無法封存。';

  @override
  String get accountsDeleteInUseError => '此帳戶仍在使用中，無法刪除。';

  @override
  String get accountsFormAddTitle => '新帳戶';

  @override
  String get accountsFormEditTitle => '編輯帳戶';

  @override
  String get accountsFormName => '名稱';

  @override
  String get accountsFormType => '帳戶類型';

  @override
  String get accountsFormCurrency => '幣別';

  @override
  String get accountsFormOpeningBalance => '期初餘額';

  @override
  String get accountsFormIcon => '圖示';

  @override
  String get accountsFormColor => '顏色';

  @override
  String get accountsFormPickType => '選擇帳戶類型';

  @override
  String get accountsFormPickCurrency => '選擇幣別';

  @override
  String get accountsFormNotFound => '此帳戶已不存在。';

  @override
  String get accountFormCurrencyLockedError => '此帳戶已有交易或啟用中的週期性交易使用，無法變更幣別。';

  @override
  String get accountsTypePickerTitle => '選擇帳戶類型';

  @override
  String get accountsTypeCreateInlineCta => '建立新的帳戶類型';

  @override
  String get accountsTypeFormTitle => '新帳戶類型';

  @override
  String get accountsTypeFormName => '名稱';

  @override
  String get accountsTypeFormDefaultCurrency => '預設幣別';

  @override
  String get accountsCurrencyPickerTitle => '選擇幣別';

  @override
  String get settingsSectionAppearance => '外觀';

  @override
  String get settingsSectionGeneral => '一般';

  @override
  String get settingsThemeLabel => '主題';

  @override
  String get settingsThemeLight => '淺色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsLanguageLabel => '語言';

  @override
  String get settingsLanguageSystem => '跟隨系統';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageZhTw => '繁體中文';

  @override
  String get settingsLanguageZhCn => '简体中文';

  @override
  String get settingsDefaultCurrencyLabel => '預設幣別';

  @override
  String get settingsDefaultCurrencyPickerTitle => '選擇預設幣別';

  @override
  String get settingsManageCategories => '管理分類';

  @override
  String settingsSplashDisplayTextHint(String dateToken, String daysToken) {
    return '可使用 $dateToken 與 $daysToken 作為變數';
  }

  @override
  String get txAddTitle => '新增交易';

  @override
  String get txEditTitle => '編輯交易';

  @override
  String get txCategoryLabel => '分類';

  @override
  String get txCategoryEmpty => '選擇分類';

  @override
  String get txAccountLabel => '帳戶';

  @override
  String get txAccountEmpty => '目前沒有可用帳戶——請先建立一個';

  @override
  String get txAccountPickerTitle => '選擇帳戶';

  @override
  String get txDateLabel => '日期';

  @override
  String get txMemoLabel => '備註';

  @override
  String get txMemoSuggestionsMore => '更多';

  @override
  String get txMemoPickerTitle => '備註';

  @override
  String get txAmountRequired => '請輸入金額';

  @override
  String get txCreateAccountCta => '建立帳戶';

  @override
  String get txTransactionNotFound => '找不到此筆交易';

  @override
  String get txSaveFailedSnackbar => '儲存失敗,請再試一次。';

  @override
  String get txDeleteFailedSnackbar => '刪除失敗,請再試一次。';

  @override
  String get txDeleteConfirmTitle => '要刪除這筆交易嗎?';

  @override
  String get txDeleteConfirmBody => '此交易將永久移除,且無法復原。';

  @override
  String get txDiscardConfirmTitle => '捨棄編輯?';

  @override
  String get txDiscardConfirmBody => '尚未儲存的變更將會遺失。';

  @override
  String get txCurrencyChangeConfirmTitle => '切換幣別?';

  @override
  String get txCurrencyChangeConfirmBody => '切換此帳戶將更改貨幣。目前金額或計算結果將被清除。';

  @override
  String get txKeypadClear => '清除金額';

  @override
  String get txKeypadBackspace => '退格';

  @override
  String get txKeypadAdd => '加';

  @override
  String get txKeypadSubtract => '減';

  @override
  String get txKeypadMultiply => '乘';

  @override
  String get txKeypadDivide => '除';

  @override
  String get txKeypadEquals => '等於';

  @override
  String get txKeypadPercent => '百分比';

  @override
  String get homeEmptyDayMessage => '無交易';

  @override
  String get homeJumpToToday => '跳至今天';

  @override
  String get homeDeleteUndoSnackbar => '交易已刪除';

  @override
  String get homeDayLabelToday => '今天';

  @override
  String get homeDayNavPrevLabel => '前一天';

  @override
  String get homeDayNavNextLabel => '後一天';

  @override
  String get txCurrencyLabel => '幣別';

  @override
  String get txCurrencyPickerTitle => '選擇幣別';

  @override
  String get txCurrencySearchHint => '搜尋幣別';

  @override
  String get txCurrencyChangeConfirmAction => '更換並清除';

  @override
  String txAmountPlaceholderInCurrency(String code) {
    return '輸入 $code 金額';
  }

  @override
  String get txCurrencyPickerNoResults => '找不到幣別';

  @override
  String get txCurrencyPickerChangeConfirmBody => '更改貨幣將清除目前金額或計算結果。';

  @override
  String accountsBalanceMore(int count) {
    return '+$count 個更多';
  }

  @override
  String get shoppingListScreenTitle => '購物清單';

  @override
  String get shoppingListDeleteUndoSnackbar => '草稿已刪除';

  @override
  String get shoppingListDeleteAction => '刪除';

  @override
  String get shoppingListScreenEmptyBody => '尚無待支出';

  @override
  String get shoppingListScreenEmptyCta => '加入購物清單';

  @override
  String get shoppingListScreenRetry => '重試';

  @override
  String get currencyUsd => '美元';

  @override
  String get currencyEur => '歐元';

  @override
  String get currencyJpy => '日圓';

  @override
  String get currencyTwd => '新台幣';

  @override
  String get currencyCny => '人民幣';

  @override
  String get currencyHkd => '港幣';

  @override
  String get currencyGbp => '英鎊';

  @override
  String get currencyCad => '加拿大元';

  @override
  String get currencySgd => '新加坡元';

  @override
  String get currencyAud => '澳幣';

  @override
  String get currencyNzd => '紐西蘭元';

  @override
  String get shoppingListEditDraftTitle => '編輯草稿';

  @override
  String get shoppingListAddToListAction => '加入購物清單';

  @override
  String get shoppingListSaveDraftAction => '儲存草稿';

  @override
  String get shoppingListSaveToTransactionAction => '儲存為交易';

  @override
  String get shoppingListArchivedAccountWarning => '帳戶已封存——轉換前請先更換';

  @override
  String get shoppingListArchivedCategoryWarning => '類別已封存——轉換前請先更換';

  @override
  String get shoppingListSaveFailedSnackbar => '草稿儲存失敗';

  @override
  String get shoppingListConvertFailedSnackbar => '草稿轉換失敗';

  @override
  String get shoppingListDraftNotFoundSnackbar => '找不到草稿';

  @override
  String get shoppingListSavedDraftSnackbar => '草稿已儲存';

  @override
  String get shoppingListConvertedSnackbar => '草稿已轉換為交易';

  @override
  String get manageAccountsTitle => '管理帳戶';

  @override
  String get manageAccountsCreateCta => '建立帳戶';

  @override
  String manageAccountsSetDefaultSuccess(String name) {
    return '$name 已設為預設帳戶。';
  }

  @override
  String get manageAccountsSetDefaultFailed => '無法變更預設帳戶，請重試。';

  @override
  String get manageAccountsLoadError => '無法載入帳戶。';

  @override
  String manageAccountsTileSubtitleMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' +$count 個',
      one: ' +1 個',
    );
    return '$_temp0';
  }

  @override
  String get manageAccountsTileSubtitleAddCta => '新增帳戶';

  @override
  String get manageAccountsBodyEmpty => '還沒有帳戶，建立一個開始吧。';

  @override
  String get analysisTitle => '分析';

  @override
  String get analysisSearchPrompt => '搜尋備註以尋找交易';

  @override
  String get analysisNoResults => '找不到交易紀錄';

  @override
  String analysisTransactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 筆交易';
  }

  @override
  String get analysisSearchTotal => '總計';

  @override
  String get analysisErrorMessage => '搜尋時發生錯誤';

  @override
  String get analysisDrilldownEmpty => '此期間沒有交易';

  @override
  String analysisDrilldownShowMore(int count) {
    return '再顯示 $count 項';
  }

  @override
  String get analysisRatesStale => '使用上次取得的匯率';

  @override
  String get settingsRecurringTile => '週期性交易';

  @override
  String get recurringRulesTitle => '週期性交易';

  @override
  String get recurringEmptyHeading => '尚未建立週期性規則';

  @override
  String get recurringEmptyBody =>
      '為房租、訂閱或任何重複的支出設定一條規則，Ledgerly 會在到期日為你建立一筆待處理交易。';

  @override
  String get recurringEmptyCta => '建立規則';

  @override
  String get recurringFabNew => '新規則';

  @override
  String get recurringRulesLoadError => '無法載入規則。';

  @override
  String get recurringRulesLoadRetry => '重試';

  @override
  String recurringTileNextDue(String date) {
    return '下次：$date';
  }

  @override
  String get recurringTilePaused => '已暫停';

  @override
  String get recurringSwipePause => '暫停';

  @override
  String get recurringSwipeResume => '繼續';

  @override
  String get recurringSwipeDelete => '刪除';

  @override
  String recurringPausedSnack(String ruleName) {
    return '已暫停 — $ruleName';
  }

  @override
  String recurringResumedSnack(String ruleName, String date) {
    return '已恢復 — $ruleName，下次到期 $date。暫停期間錯過的週期不會補產生。';
  }

  @override
  String get recurringDeletedSnack => '規則已刪除';

  @override
  String get recurringFormCreateTitle => '新規則';

  @override
  String get recurringFormEditTitle => '編輯規則';

  @override
  String get recurringFormNamePlaceholder => '規則名稱';

  @override
  String get recurringFrequencyDaily => '每日';

  @override
  String get recurringFrequencyWeekly => '每週';

  @override
  String get recurringFrequencyMonthly => '每月';

  @override
  String get recurringFrequencyYearly => '每年';

  @override
  String get recurringDailyHelper => '從今天起每天產生一筆待處理交易。';

  @override
  String get recurringDayOfMonthHint => '若該月較短，規則會使用該月最後一天。';

  @override
  String get recurringFieldRequired => '必填';

  @override
  String get recurringSaveCreate => '建立';

  @override
  String get recurringSaveUpdate => '儲存';

  @override
  String get recurringSavedCreate => '規則已建立';

  @override
  String get recurringSavedUpdate => '規則已更新';

  @override
  String get recurringDeleteRule => '刪除規則';

  @override
  String get recurringDeleteConfirm => '刪除此規則？已產生的待處理項目仍會保留在「待處理交易」中。';

  @override
  String recurringEditWillNotAffectPending(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    return '此規則目前有 $countString 筆待處理項目，以下編輯不會更改它們 — 請在主畫面審核或略過。';
  }

  @override
  String get recurringRuleHasError => '此規則上次同步時發生問題。';

  @override
  String get recurringSavedButGenerationFailed =>
      '已儲存 — 但首次執行遇到問題，我們會在下次啟動時重試。';

  @override
  String get homePendingSectionTitle => '待處理';

  @override
  String get homePendingApprove => '核准';

  @override
  String get homePendingSkip => '略過此次';

  @override
  String homePendingApprovedSnack(String ruleName) {
    return '已核准 — $ruleName';
  }

  @override
  String get homePendingSkippedSnack => '已略過此次';

  @override
  String get homePendingLoadError => '無法載入待處理項目。';

  @override
  String homePendingShowMore(int count) {
    return '再顯示 $count 項';
  }

  @override
  String get homePendingShowFewer => '顯示較少';

  @override
  String get approximatelyPrefix => '約';

  @override
  String get convertedTotalLabel => '總計';

  @override
  String get homeSummaryUnconvertedHeader => '未換算';

  @override
  String get chartsPeriodDay => '日';

  @override
  String get chartsPeriodWeek => '週';

  @override
  String get chartsPeriodMonth => '月';

  @override
  String get chartsPeriodYear => '年';

  @override
  String get chartsTypeExpense => '支出';

  @override
  String get chartsTypeIncome => '收入';

  @override
  String get chartsDimensionCategory => '類別';

  @override
  String get chartsDimensionAccount => '帳戶';

  @override
  String get chartsDimensionCurrency => '幣別';

  @override
  String get chartsMixedCurrencies => '顯示原始幣別金額';

  @override
  String get chartsRatesRequired => '等待匯率資料';

  @override
  String get chartsTotal => '總計';

  @override
  String get chartsAutoSwitchedToCurrency => '改以幣別檢視 — 尚未取得類別檢視所需的匯率。';

  @override
  String get chartsPieChart => '圓餅圖';

  @override
  String get chartsBarChart => '長條圖';

  @override
  String chartsExcludedCurrencies(String codes) {
    return '已排除：$codes — 尚未取得匯率';
  }

  @override
  String get settingsNewVersionBadge => '新版本';

  @override
  String get settingsNewVersionOpenFailed => '無法開啟下載連結';

  @override
  String settingsUpdateConfirmTitle(String version) {
    return '更新至 $version？';
  }

  @override
  String settingsUpdateConfirmBody(String sizeMb) {
    return 'Ledgerly 將下載約 $sizeMb MB 並安裝更新。完成前請保持 Ledgerly 開啟。安裝更新時 Ledgerly 會關閉，之後請重新開啟。';
  }

  @override
  String get settingsUpdateDownloadAction => '下載';

  @override
  String settingsUpdateDownloading(int percent) {
    return '下載中 $percent%';
  }

  @override
  String get settingsUpdateInstall => '安裝';

  @override
  String get settingsUpdateInstalling => '安裝中…';

  @override
  String get settingsUpdatePermissionNeeded => '請允許 Ledgerly 安裝應用程式，然後輕觸「安裝」。';

  @override
  String get settingsUpdateFailedNetwork => '下載失敗，請檢查網路後重試。';

  @override
  String get settingsUpdateFailedChecksum => '下載的檔案已損毀，請重試。';

  @override
  String get settingsUpdateFailedStorage => '儲存空間不足，無法更新。';

  @override
  String get settingsUpdateFailedSignature => '此 Ledgerly 的簽署與正式版本不同，無法直接更新。';

  @override
  String get settingsUpdateFailedGeneric => '無法安裝更新。';

  @override
  String get settingsUpdateOpenInBrowser => '在瀏覽器中開啟';

  @override
  String get settingsImportCsvTile => '從 CSV 匯入';

  @override
  String get csvImportTitle => '從 CSV 匯入';

  @override
  String get csvImportIntro => '匯入從記帳城市或 Ledgerly 匯出的交易。';

  @override
  String get csvImportPrivacyNote => '檔案只會在此裝置上讀取，不會上傳。';

  @override
  String get csvImportChooseFile => '選擇 CSV 檔案';

  @override
  String get csvImportReading => '正在讀取檔案…';

  @override
  String get csvImportErrorNotUtf8 => '此檔案不是 UTF-8 文字。';

  @override
  String get csvImportErrorEmpty => '此檔案沒有任何交易。';

  @override
  String csvImportErrorMissingColumns(String columns) {
    return '缺少欄位：$columns';
  }

  @override
  String get csvImportErrorParse => '無法以 CSV 格式讀取此檔案。';

  @override
  String get csvImportErrorRead => '無法讀取此檔案。';

  @override
  String get csvImportErrorCommit => '匯入失敗，未匯入任何資料。';

  @override
  String get csvImportChooseAnother => '選擇其他檔案';

  @override
  String get csvImportBalanceNote => '匯入的交易會改變所屬帳戶的餘額。';

  @override
  String get csvImportSectionAccounts => '帳戶';

  @override
  String get csvImportSectionCategories => '類別';

  @override
  String get csvImportSectionSkipped => '略過的列';

  @override
  String csvImportRowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '$_temp0';
  }

  @override
  String get csvImportAccountNeedsChoice => '請選擇匯入位置';

  @override
  String get csvImportAccountMatchedByType => '依帳戶類型配對';

  @override
  String get csvImportNewBadge => '新增';

  @override
  String get csvImportAccountUseExisting => '使用現有帳戶';

  @override
  String csvImportAccountArchived(String name) {
    return '$name（已封存）';
  }

  @override
  String csvImportAccountCreate(String name, String type) {
    return '建立帳戶「$name」（$type）';
  }

  @override
  String csvImportAccountCreateWithType(String name) {
    return '建立帳戶類型及帳戶「$name」';
  }

  @override
  String get csvImportCategoriesExisting => '使用現有類別';

  @override
  String get csvImportCategoriesNew => '將會建立';

  @override
  String csvImportDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆已存在，將略過',
    );
    return '$_temp0';
  }

  @override
  String csvImportInvalidRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆無效資料將略過',
    );
    return '$_temp0';
  }

  @override
  String get csvImportNothingToImport => '沒有新資料可匯入';

  @override
  String csvImportRowErrorLine(int line, String reason) {
    return '第 $line 行：$reason';
  }

  @override
  String get csvImportReasonColumnCount => '欄位不足';

  @override
  String get csvImportReasonEmptyAccount => '帳戶為空';

  @override
  String get csvImportReasonEmptyCategory => '類別為空';

  @override
  String get csvImportReasonInvalidAmount => '金額無效';

  @override
  String get csvImportReasonZeroAmount => '金額必須大於 0';

  @override
  String csvImportReasonUnknownCurrency(String code) {
    return '不支援的貨幣 $code';
  }

  @override
  String get csvImportReasonInvalidDate => '日期無效';

  @override
  String get csvImportReasonInvalidType => '類型無效';

  @override
  String csvImportConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '匯入 $count 筆交易',
    );
    return '$_temp0';
  }

  @override
  String get csvImportImporting => '正在匯入…';

  @override
  String get csvImportDoneTitle => '匯入完成';

  @override
  String csvImportDoneImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯入 $count 筆交易',
    );
    return '$_temp0';
  }

  @override
  String csvImportDoneCreated(int accounts, int categories) {
    return '已建立 $accounts 個帳戶及 $categories 個類別';
  }

  @override
  String csvImportDoneSkipped(int duplicates, int invalid) {
    return '已略過 $duplicates 筆重複及 $invalid 筆無效資料';
  }

  @override
  String get csvImportDone => '完成';

  @override
  String get settingsSectionDataManagement => '資料管理';

  @override
  String get settingsExportDataTile => '匯出資料';

  @override
  String get csvExportTitle => '匯出資料';

  @override
  String get settingsPendingTransactionsTile => '待處理交易';

  @override
  String get settingsPendingTransactionsDotSemantics => '等待核准';

  @override
  String get pendingTransactionsTitle => '待處理交易';

  @override
  String get pendingTransactionsEmpty => '沒有待處理交易。';

  @override
  String get csvExportIntro => '將交易匯出為 CSV 檔案，並選擇儲存位置。';

  @override
  String get csvExportPrivacyNote => '檔案未加密，任何取得檔案的人都能讀取你的交易。';

  @override
  String get csvExportEmpty => '沒有可匯出的交易。';

  @override
  String get csvExportRange => '日期範圍';

  @override
  String get csvExportFullRange => '使用全部期間';

  @override
  String get csvExportButton => '匯出為 CSV';

  @override
  String csvExportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯出 $count 筆交易',
    );
    return '$_temp0';
  }

  @override
  String get csvExportFailed => '無法匯出，請再試一次。';

  @override
  String get csvExportNoneInRange => '此日期範圍內沒有交易。';

  @override
  String get settingsBackupTile => 'Google 雲端硬碟備份';

  @override
  String get backupTitle => 'Google 雲端硬碟備份';

  @override
  String get backupIntro =>
      '將所有 Ledgerly 資料備份到你自己的 Google 雲端硬碟，之後可在此裝置或其他裝置上還原。';

  @override
  String get backupScopeNote => 'Ledgerly 只能開啟自己的備份檔案，看不到你在雲端硬碟中的其他檔案。';

  @override
  String get backupPrivacyNote => '備份未加密，會儲存在你的 Google 帳戶中，任何能登入該帳戶的人都能還原它。';

  @override
  String get backupSectionAccount => 'Google 帳戶';

  @override
  String get backupConnect => '連結 Google 帳戶';

  @override
  String get backupReconnectNeeded =>
      'Ledgerly 已無法存取你的 Google 雲端硬碟，請重新連結以繼續備份。';

  @override
  String get backupReconnect => '重新連結';

  @override
  String get backupDisconnect => '中斷連結';

  @override
  String get backupDisconnectConfirmTitle => '要中斷連結 Google 帳戶嗎？';

  @override
  String get backupDisconnectConfirmBody =>
      '只有此裝置會停止備份，其他裝置和 Google 雲端硬碟中的備份都不受影響。若要取消 Ledgerly 在所有裝置上的存取權，請在 Google 帳戶的「連結的應用程式」頁面中移除 Ledgerly。';

  @override
  String get backupSectionAutomatic => '自動備份';

  @override
  String get backupFrequencyOff => '關閉';

  @override
  String get backupFrequencyDaily => '每日';

  @override
  String get backupFrequencyWeekly => '每週';

  @override
  String get backupAutomaticNote => '自動備份只會在 Ledgerly 開啟時執行。';

  @override
  String get backupNow => '立即備份';

  @override
  String get backupBackingUp => '正在備份…';

  @override
  String backupLastBackup(String date, String sizeMb) {
    return '上次備份：$date · $sizeMb MB';
  }

  @override
  String get backupNoBackupYet => '此裝置尚未備份。';

  @override
  String backupTileOverdue(int days) {
    return '上次備份：$days 天前';
  }

  @override
  String get backupSectionList => 'Google 雲端硬碟中的備份';

  @override
  String get backupListEmpty => '此 Google 帳戶中還沒有備份。';

  @override
  String get backupLoadFailed => '無法連線到 Google 雲端硬碟。';

  @override
  String get backupRetry => '重試';

  @override
  String get backupThisDevice => '此裝置';

  @override
  String backupEntryDetails(String platform, String version, String sizeMb) {
    return '$platform · Ledgerly $version · $sizeMb MB';
  }

  @override
  String get backupEntryNeedsUpdate => '更新 Ledgerly 後才能還原此備份';

  @override
  String get backupRestore => '還原';

  @override
  String get backupRestoreConfirmTitle => '要還原此備份嗎？';

  @override
  String backupRestoreConfirmBody(String date) {
    return '此裝置上的所有資料都會被 $date 的備份取代，此操作無法復原。完成後 Ledgerly 會重新啟動。';
  }

  @override
  String get backupRestoreOfferTitle => '要從 Google 雲端硬碟還原嗎？';

  @override
  String backupRestoreOfferBody(String date, String platform, String version) {
    return '此 Google 帳戶中有一份 $date 的備份（$platform · Ledgerly $version），要還原嗎？此裝置上的所有資料都會被取代，完成後 Ledgerly 會重新啟動。';
  }

  @override
  String get backupRestoring => '正在還原…';

  @override
  String get backupBusy => '正在備份，完成後請再試一次。';

  @override
  String get backupRestoreFailedSnackbar => '還原失敗，已保留先前的資料。';

  @override
  String get backupDeleteConfirmTitle => '要刪除此備份嗎？';

  @override
  String backupDeleteConfirmBody(String date) {
    return '$date 的備份將從你的 Google 雲端硬碟中刪除，此操作無法復原。';
  }

  @override
  String get backupFailedNoNetwork => '沒有網路連線，請連線後再試一次。';

  @override
  String get backupFailedStorageFull => '你的 Google 儲存空間已滿，請釋出空間後再試一次。';

  @override
  String get backupFailedNewerSchema =>
      '此備份由較新版本的 Ledgerly 建立，請更新 Ledgerly 後再試一次。';

  @override
  String get backupFailedCorrupt => '備份檔案已損毀，未做任何變更。';

  @override
  String get chartsNetToday => '今日淨額';

  @override
  String get chartsNetThisWeek => '本週淨額';

  @override
  String get chartsNetThisMonth => '本月淨額';

  @override
  String get chartsNetThisYear => '今年淨額';

  @override
  String get chartsNetAllTime => '累計淨額';

  @override
  String get chartsCaptionToday => '今天';

  @override
  String get chartsCaptionThisWeek => '本週';

  @override
  String get chartsCaptionThisMonth => '本月';

  @override
  String get chartsCaptionThisYear => '今年';

  @override
  String get chartsBreakdownExpense => '支出分佈';

  @override
  String get chartsBreakdownIncome => '收入分佈';

  @override
  String get chartsTotalExpense => '總支出';

  @override
  String get chartsTotalIncome => '總收入';

  @override
  String chartsAccountExpense(String account) {
    return '$account 支出';
  }

  @override
  String chartsAccountIncome(String account) {
    return '$account 收入';
  }

  @override
  String chartsShareOfExpense(String percent) {
    return '佔支出 $percent';
  }

  @override
  String chartsShareOfIncome(String percent) {
    return '佔收入 $percent';
  }

  @override
  String chartsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個類別',
    );
    return '$_temp0';
  }

  @override
  String chartsAccountCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個帳戶',
    );
    return '$_temp0';
  }

  @override
  String chartsCurrencyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個幣別',
    );
    return '$_temp0';
  }

  @override
  String get chartsTrendDailySpending => '每日支出';

  @override
  String get chartsTrendMonthlySpending => '每月支出';

  @override
  String get chartsTrendDailyIncome => '每日收入';

  @override
  String get chartsTrendMonthlyIncome => '每月收入';

  @override
  String chartsAvgPerDay(String amount) {
    return '平均每日 $amount';
  }

  @override
  String chartsAvgPerMonth(String amount) {
    return '平均每月 $amount';
  }

  @override
  String get analysisSearchHint => '搜尋備註';

  @override
  String get analysisSearchOpen => '搜尋備註';

  @override
  String get analysisSearchClose => '關閉搜尋';

  @override
  String get chartsAllAccounts => '所有帳戶';

  @override
  String chartsAccountFilterLabel(String label) {
    return '帳戶篩選：$label';
  }

  @override
  String get chartsFilterByAccount => '依帳戶篩選';

  @override
  String chartsFilterSheetSubtitle(String period) {
    return '套用到整個頁面 · $period';
  }

  @override
  String get chartsPeriodAll => '全部';

  @override
  String get chartsAllTime => '全部時間';

  @override
  String chartsSeeCategoriesIn(String account) {
    return '查看 $account 的類別';
  }

  @override
  String chartsClearSliceFilter(String label) {
    return '只顯示 $label，清除篩選';
  }

  @override
  String get chartsCloseTransactions => '關閉交易列表';

  @override
  String get chartsEmptyTitleExpense => '此期間沒有支出';

  @override
  String get chartsEmptyTitleIncome => '此期間沒有收入';

  @override
  String chartsEmptyTitleAccountExpense(String account) {
    return '$account 此期間沒有支出';
  }

  @override
  String chartsEmptyTitleAccountIncome(String account) {
    return '$account 此期間沒有收入';
  }

  @override
  String chartsEmptySwitchType(String type) {
    return '切換到$type或選擇其他期間。';
  }

  @override
  String get chartsEmptyPickAnother => '請選擇其他帳戶或期間。';

  @override
  String get chartsPreviousPeriod => '上一個期間';

  @override
  String get chartsNextPeriod => '下一個期間';

  @override
  String get chartsPickDay => '選擇日期';

  @override
  String get chartsPickWeek => '選擇週';

  @override
  String get chartsPickMonth => '選擇月份';

  @override
  String get chartsPickYear => '選擇年份';

  @override
  String chartsPickerSelected(String period) {
    return '已選：$period';
  }

  @override
  String chartsPickerOpenLabel(String title, String period) {
    return '$title，已選：$period';
  }

  @override
  String get chartsPickerWeekColumn => '週';

  @override
  String chartsPickerWeekNumber(int week) {
    return '$week週';
  }

  @override
  String chartsPickerWeekRow(int week, String range) {
    return '第 $week 週，$range';
  }

  @override
  String chartsPickerChooseMonth(String month) {
    return '選擇月份，目前為 $month';
  }

  @override
  String chartsPickerChooseYear(String year) {
    return '選擇年份，目前為 $year';
  }

  @override
  String get chartsPickerPreviousMonth => '上個月';

  @override
  String get chartsPickerNextMonth => '下個月';

  @override
  String get chartsPickerPreviousYear => '上一年';

  @override
  String get chartsPickerNextYear => '下一年';

  @override
  String chartsPickerRecordsStart(String date) {
    return '記錄始於 $date。';
  }
}
