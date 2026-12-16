// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
