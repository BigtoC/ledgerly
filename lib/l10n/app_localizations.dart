import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale('zh', 'CN'),
    Locale('zh', 'TW'),
  ];

  /// Application title shown on the launcher and in the app bar.
  ///
  /// In en, this message translates to:
  /// **'Ledgerly'**
  String get appTitle;

  /// PRD 656. Bottom-nav tab 1 label.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// PRD 656. Bottom-nav tab 2 label. Renamed from Accounts to Analysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get navAnalysis;

  /// PRD 656. Bottom-nav tab 3 label.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Primary CTA label reused across Add/Edit forms (transactions, categories, accounts, settings).
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Form dismiss / confirm-discard dialog negative action.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Swipe action and confirm-delete dialog positive action.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// PRD 737. Categories list swipe action for rows that have transactions (archive-instead-of-delete). Wave 4 §3.2 rename: was commonArchive — only used by categories slice.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get categoriesArchiveAction;

  /// PRD 695. Undo snackbar action after delete.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// PRD 689. Confirm-discard dialog positive action when abandoning unsaved transaction-form edits. Wave 4 §3.2 rename: was commonDiscard — only used by transactions slice.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get txDiscardAction;

  /// PRD 683. Expense/income segmented control — expense option.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get transactionTypeExpense;

  /// PRD 683. Expense/income segmented control — income option.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get transactionTypeIncome;

  /// PRD 695. Home screen empty-state title shown on first run.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get homeEmptyTitle;

  /// PRD 666. Home screen empty-state primary CTA.
  ///
  /// In en, this message translates to:
  /// **'Log first transaction'**
  String get homeEmptyCta;

  /// PRD 657. Home FAB semantics label (a11y).
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get homeFabLabel;

  /// PRD 672. Home summary strip — expense row label (day-neutral; was 'Today expense').
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get homeSummaryTodayExpense;

  /// PRD 672. Home summary strip — income row label (day-neutral; was 'Today income').
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get homeSummaryTodayIncome;

  /// PRD 672. Home summary strip — month net row label.
  ///
  /// In en, this message translates to:
  /// **'Month net'**
  String get homeSummaryMonthNet;

  /// Home summary card label for the selected day's income minus expense.
  ///
  /// In en, this message translates to:
  /// **'Day net'**
  String get homeSummaryDayNet;

  /// Screen-reader label of the Home summary card's bar comparing the selected day's income and expense.
  ///
  /// In en, this message translates to:
  /// **'Income {incomePercent}%, expense {expensePercent}%'**
  String homeSummaryRatioLabel(int incomePercent, int expensePercent);

  /// PRD 690, 696. Generic save-failure snackbar.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorSnackbarGeneric;

  /// PRD 464. Seeded expense category — Food. DB l10n_key: category.food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// PRD 464. Seeded expense category — Drinks. DB l10n_key: category.drinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get categoryDrinks;

  /// PRD 466. Seeded expense category — Transportation. DB l10n_key: category.transportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get categoryTransportation;

  /// PRD 467. Seeded expense category — Shopping. DB l10n_key: category.shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// PRD 468. Seeded expense category — Housing. DB l10n_key: category.housing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get categoryHousing;

  /// PRD 469. Seeded expense category — Entertainment. DB l10n_key: category.entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// PRD 470. Seeded expense category — Medical. DB l10n_key: category.medical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get categoryMedical;

  /// PRD 471. Seeded expense category — Education. DB l10n_key: category.education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoryEducation;

  /// PRD 472. Retired expense category — Personal. No longer seeded; schema v7 deletes unused rows and archives used ones, so this label only names archived rows that still hold history. DB l10n_key: category.personal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// PRD 473. Seeded expense category — Travel. DB l10n_key: category.travel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get categoryTravel;

  /// PRD 474. Seeded expense category — 3C (consumer electronics; phone/computer/gadgets). DB l10n_key: category.threeC.
  ///
  /// In en, this message translates to:
  /// **'3C'**
  String get categoryThreeC;

  /// PRD 475. Seeded expense category — Miscellaneous. DB l10n_key: category.miscellaneous.
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get categoryMiscellaneous;

  /// PRD 476. Seeded expense category — Other. DB l10n_key: category.other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// Seeded expense category — Investment (money put into funds, stocks, crypto or insurance; distinct from the category.income.investment row). DB l10n_key: category.investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get categoryInvestment;

  /// PRD 485. Seeded income category — Salary. DB l10n_key: category.income.salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get categoryIncomeSalary;

  /// PRD 486. Seeded income category — Freelance. DB l10n_key: category.income.freelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get categoryIncomeFreelance;

  /// PRD 487. Seeded income category — Investment (distinct from the accountType.investment row). DB l10n_key: category.income.investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get categoryIncomeInvestment;

  /// PRD 488. Seeded income category — Gift. DB l10n_key: category.income.gift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get categoryIncomeGift;

  /// PRD 489. Seeded income category — Other Income. DB l10n_key: category.income.other.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get categoryIncomeOther;

  /// PRD 499. Seeded account type — Cash. DB l10n_key: accountType.cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// PRD 500. Seeded account type — Investment (distinct from the category.income.investment row). DB l10n_key: accountType.investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get accountTypeInvestment;

  /// PRD 527, 547. Default splash 'Enter' button label.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get splashEnter;

  /// M4 placeholder. First-run splash prompt to set the start date.
  ///
  /// In en, this message translates to:
  /// **'Set start date'**
  String get splashSetStartDate;

  /// PRD 551. Day-counter secondary label on splash.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get splashDayCountLabel;

  /// PRD 544. Settings section header for the splash group.
  ///
  /// In en, this message translates to:
  /// **'Splash screen'**
  String get settingsSplashSection;

  /// PRD 544. Toggle label for enabling the splash screen.
  ///
  /// In en, this message translates to:
  /// **'Show splash screen'**
  String get settingsSplashEnabled;

  /// PRD 545. Date-picker label for the splash start date.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get settingsSplashStartDate;

  /// PRD 546. Free-text field label for the splash display text template.
  ///
  /// In en, this message translates to:
  /// **'Display text'**
  String get settingsSplashDisplayText;

  /// PRD 547. Free-text field label for the splash button label.
  ///
  /// In en, this message translates to:
  /// **'Button label'**
  String get settingsSplashButtonLabel;

  /// Settings splash subsection — opens the splash screen as a preview. Tapping the splash Enter button pops back to settings.
  ///
  /// In en, this message translates to:
  /// **'Preview splash screen'**
  String get settingsSplashPreviewCta;

  /// PRD 728. AppBar title for the Categories management screen (Settings → Manage Categories).
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get categoriesManageTitle;

  /// PRD 728, 733. FAB label and inline empty-section CTA to open the category form sheet in Add mode.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoriesAddCta;

  /// PRD 731. Section header for the expense category group on the management screen.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categoriesSectionExpense;

  /// PRD 731. Section header for the income category group on the management screen.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoriesSectionIncome;

  /// PRD 732. Category form sheet — display name text field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoriesFormNameLabel;

  /// PRD 732. Category form sheet — icon picker label.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categoriesFormIconLabel;

  /// PRD 732. Category form sheet — color picker label.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoriesFormColorLabel;

  /// PRD 732. Category form sheet — expense/income segmented control label.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get categoriesFormTypeLabel;

  /// PRD 293-294, 735-737. Inline hint shown beneath the disabled type toggle in Edit mode — category type is immutable once transactions reference the row.
  ///
  /// In en, this message translates to:
  /// **'Type cannot change after first use'**
  String get categoriesFormTypeLockedHint;

  /// PRD 695, 737. SnackBar text shown after archiving a category; pairs with commonUndo as the action label.
  ///
  /// In en, this message translates to:
  /// **'Category archived'**
  String get categoriesArchiveUndoSnackbar;

  /// PRD 737. Confirm-delete dialog title — unused custom categories only.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get categoriesDeleteConfirmTitle;

  /// PRD 737. Confirm-delete dialog body — unused custom categories only.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get categoriesDeleteConfirmBody;

  /// PRD 737. SnackBar shown when a delete is blocked because transactions, recurring rules or shopping-list drafts still reference the category.
  ///
  /// In en, this message translates to:
  /// **'This category is still in use, so it can\'t be deleted.'**
  String get categoriesDeleteInUseError;

  /// PRD 737. SnackBar shown when an archive is blocked because an active recurring rule still uses the category.
  ///
  /// In en, this message translates to:
  /// **'An active recurring transaction uses this category, so it can\'t be archived.'**
  String get categoriesArchiveRecurringRuleError;

  /// PRD 683, 715. Category picker sheet title when opened for an expense transaction.
  ///
  /// In en, this message translates to:
  /// **'Pick expense category'**
  String get categoriesPickerTitleExpense;

  /// PRD 683, 715. Category picker sheet title when opened for an income transaction.
  ///
  /// In en, this message translates to:
  /// **'Pick income category'**
  String get categoriesPickerTitleIncome;

  /// PRD 715. Empty-state CTA inside the picker sheet; closes the sheet and resolves null so the caller decides the next step (per wave-0 §2.3 and categories-plan §5).
  ///
  /// In en, this message translates to:
  /// **'No categories yet — Create one'**
  String get categoriesPickerEmptyCta;

  /// Accounts plan §4. Section header for the collapsible archived-accounts group beneath the active list.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get accountsArchivedSectionLabel;

  /// Accounts plan §4, §6. Row overflow / swipe action to mark the account as the default account.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get accountsSetDefaultAction;

  /// Accounts plan §4, §6. Badge shown on the currently-default account tile.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get accountsDefaultBadge;

  /// Accounts plan §4, §7. Swipe action label when the account is referenced by at least one transaction and therefore cannot be deleted.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get accountsArchiveAction;

  /// Accounts plan §4, §7. Swipe action label when the account is custom, unreferenced, and has zero opening balance.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accountsDeleteAction;

  /// Accounts plan §7. SnackBar text shown after archiving an account; pairs with commonUndo as the action label.
  ///
  /// In en, this message translates to:
  /// **'Account archived'**
  String get accountsArchiveUndoSnackbar;

  /// Accounts plan §7. Confirm-delete dialog title — unused custom accounts only.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get accountsDeleteConfirmTitle;

  /// Accounts plan §7. Confirm-delete dialog body — unused custom accounts only.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get accountsDeleteConfirmBody;

  /// Accounts plan §7. Tooltip / snackbar shown when the user tries to archive the last remaining active account.
  ///
  /// In en, this message translates to:
  /// **'Cannot archive the only active account'**
  String get accountsArchiveLastActiveBlocked;

  /// Accounts plan §7. Dialog title shown when the user tries to delete the currently-default account; prompts them to choose a new default first.
  ///
  /// In en, this message translates to:
  /// **'Change default account'**
  String get accountsDeleteDefaultBlockedTitle;

  /// Accounts plan §7. Dialog body — cannot delete the default account until a different default is selected.
  ///
  /// In en, this message translates to:
  /// **'Choose another default account before deleting this one.'**
  String get accountsDeleteDefaultBlockedBody;

  /// Accounts plan §7. SnackBar shown when an archive is blocked because an active recurring rule still uses the account.
  ///
  /// In en, this message translates to:
  /// **'An active recurring transaction uses this account, so it can\'t be archived.'**
  String get accountsArchiveRecurringRuleError;

  /// Accounts plan §7. SnackBar shown when a delete is blocked because transactions, recurring rules or shopping-list drafts still reference the account.
  ///
  /// In en, this message translates to:
  /// **'This account is still in use, so it can\'t be deleted.'**
  String get accountsDeleteInUseError;

  /// PRD 643. AppBar title for /settings/manage-accounts/new (Add mode).
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountsFormAddTitle;

  /// PRD 644. AppBar title for /settings/manage-accounts/:id (Edit mode).
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountsFormEditTitle;

  /// Accounts plan §5. Account form — display-name text field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountsFormName;

  /// Accounts plan §5. Account form — account-type picker label.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountsFormType;

  /// Accounts plan §5. Account form — currency picker label.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get accountsFormCurrency;

  /// Accounts plan §5. Account form — opening balance numeric field label.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get accountsFormOpeningBalance;

  /// Accounts plan §5. Account form — icon picker label.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get accountsFormIcon;

  /// Accounts plan §5. Account form — color picker label.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get accountsFormColor;

  /// Accounts plan §5. Placeholder shown on the account-type picker trigger when no type is selected.
  ///
  /// In en, this message translates to:
  /// **'Pick account type'**
  String get accountsFormPickType;

  /// Accounts plan §5. Placeholder shown on the currency picker trigger when no currency is selected.
  ///
  /// In en, this message translates to:
  /// **'Pick currency'**
  String get accountsFormPickCurrency;

  /// Accounts plan §5. Recoverable not-found state shown when /settings/manage-accounts/:id targets a row that has been deleted.
  ///
  /// In en, this message translates to:
  /// **'This account no longer exists.'**
  String get accountsFormNotFound;

  /// Accounts plan §5. Inline error in the account form when the repository rejects a currency change on an account that transactions or active recurring rules already use.
  ///
  /// In en, this message translates to:
  /// **'This account\'s currency can\'t change because transactions or an active recurring transaction use it.'**
  String get accountFormCurrencyLockedError;

  /// Accounts plan §5. Title for the account-type picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Pick account type'**
  String get accountsTypePickerTitle;

  /// Accounts plan §5. Inline CTA at the bottom of the account-type picker — opens a nested form to create a custom account type.
  ///
  /// In en, this message translates to:
  /// **'Create new account type'**
  String get accountsTypeCreateInlineCta;

  /// Accounts plan §5. Title for the nested 'create account type' form launched from the picker sheet.
  ///
  /// In en, this message translates to:
  /// **'New account type'**
  String get accountsTypeFormTitle;

  /// Accounts plan §5. Inline account-type form — display-name text field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountsTypeFormName;

  /// Accounts plan §5. Inline account-type form — default-currency picker label.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get accountsTypeFormDefaultCurrency;

  /// Accounts plan §5, §8. Title for the currency picker sheet opened from the account form.
  ///
  /// In en, this message translates to:
  /// **'Pick currency'**
  String get accountsCurrencyPickerTitle;

  /// Settings plan §5. Section header for theme + language group.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// Settings plan §5. Section header for default-account + default-currency group.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// Settings plan §3.2. Label for the theme-mode selector.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// Settings plan §3.2. Theme-mode option — light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Settings plan §3.2. Theme-mode option — dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Settings plan §3.2. Label for the language selector.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// Settings plan §3.2. Language selector — follow system locale (null).
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// Settings plan §3.2. Language option — English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// Settings plan §3.2. Language option — Traditional Chinese (zh_TW).
  ///
  /// In en, this message translates to:
  /// **'繁體中文 (Traditional Chinese)'**
  String get settingsLanguageZhTw;

  /// Settings plan §3.2. Language option — Simplified Chinese (zh_CN).
  ///
  /// In en, this message translates to:
  /// **'简体中文 (Simplified Chinese)'**
  String get settingsLanguageZhCn;

  /// Settings plan §3.2, §8. Label for the default-currency tile.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsDefaultCurrencyLabel;

  /// Settings plan §8. Title for the default-currency picker bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Pick default currency'**
  String get settingsDefaultCurrencyPickerTitle;

  /// Settings plan §3.2, §5. ListTile label that navigates to /settings/categories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get settingsManageCategories;

  /// Settings plan §6. Hint text under the splash display-text field explaining the template variables. The placeholders are named `dateToken` / `daysToken` (not `date` / `days`) because the call site passes the literal strings '{date}' and '{days}' as arguments — these are the actual MessageFormat-looking tokens that DateHelpers.applySplashTemplateSegments substitutes. gen_l10n itself cannot embed literal { / } in a plain message, so the indirection through real placeholders is how the hint advertises the correct token form.
  ///
  /// In en, this message translates to:
  /// **'Use {dateToken} and {daysToken} as placeholders'**
  String settingsSplashDisplayTextHint(String dateToken, String daysToken);

  /// Wave 2 §4.2. AppBar title for /home/add.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get txAddTitle;

  /// Wave 2 §4.2. AppBar title for /home/edit/:id.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get txEditTitle;

  /// Wave 2 §4.1. Category-row label in the form.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txCategoryLabel;

  /// Wave 2 §4.1. Subtitle shown on the category chip before the user picks one.
  ///
  /// In en, this message translates to:
  /// **'Select a category'**
  String get txCategoryEmpty;

  /// Wave 2 §4.1. Account-row label in the form.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get txAccountLabel;

  /// Wave 2 §6. Subtitle for the empty account picker / no-active-account state.
  ///
  /// In en, this message translates to:
  /// **'No active accounts — create one first'**
  String get txAccountEmpty;

  /// Wave 2 §4.1. Title of the account picker bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Pick account'**
  String get txAccountPickerTitle;

  /// Wave 2 §4.1. Date-row label in the form.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get txDateLabel;

  /// Wave 2 §4.1. Memo text-field label.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get txMemoLabel;

  /// Trailing chip after the memo suggestion chips when the category has more memos than fit; opens a sheet listing all of them.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get txMemoSuggestionsMore;

  /// Title of the bottom sheet listing every memo used in the selected category, newest first.
  ///
  /// In en, this message translates to:
  /// **'Memos'**
  String get txMemoPickerTitle;

  /// Wave 2 §9. Inline validation hint shown on the amount display when amountMinorUnits is 0 after a save attempt.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get txAmountRequired;

  /// Wave 2 §6. CTA shown on the no-active-account empty state. Navigates to /settings/manage-accounts/new.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get txCreateAccountCta;

  /// Wave 2 §10. Recoverable not-found state shown when hydrateForEdit cannot resolve the row.
  ///
  /// In en, this message translates to:
  /// **'Transaction not found'**
  String get txTransactionNotFound;

  /// Wave 2 §9. SnackBar shown when TransactionRepository.save throws.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save transaction. Please try again.'**
  String get txSaveFailedSnackbar;

  /// Wave 2 §9. SnackBar shown when TransactionRepository.delete throws.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete transaction. Please try again.'**
  String get txDeleteFailedSnackbar;

  /// Wave 2 §9. Confirm-delete dialog title (Edit mode only).
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get txDeleteConfirmTitle;

  /// Wave 2 §9. Confirm-delete dialog body.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the transaction. This cannot be undone.'**
  String get txDeleteConfirmBody;

  /// Wave 2 §9. Confirm-discard dialog title shown when state.isDirty on back-nav.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get txDiscardConfirmTitle;

  /// Wave 2 §9. Confirm-discard dialog body.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved edits will be lost.'**
  String get txDiscardConfirmBody;

  /// Wave 2 risk #9. Confirm dialog title when the user picks an account with a different currency after entering an amount.
  ///
  /// In en, this message translates to:
  /// **'Switch currency?'**
  String get txCurrencyChangeConfirmTitle;

  /// Wave 2 risk #9. Confirm dialog body for the currency-change clear flow.
  ///
  /// In en, this message translates to:
  /// **'Switching to this account changes the currency. The current amount or calculation will be cleared.'**
  String get txCurrencyChangeConfirmBody;

  /// Semantics label for the calculator keypad AC key, and the long-press action on its ⌫ key.
  ///
  /// In en, this message translates to:
  /// **'Clear amount'**
  String get txKeypadClear;

  /// Wave 2 §8. Tooltip / a11y label for the calculator keypad ⌫ key.
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get txKeypadBackspace;

  /// Semantics label for the + (add) operator key on the calculator keypad.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get txKeypadAdd;

  /// Semantics label for the − (subtract) operator key on the calculator keypad.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get txKeypadSubtract;

  /// Semantics label for the × (multiply) operator key on the calculator keypad.
  ///
  /// In en, this message translates to:
  /// **'Multiply'**
  String get txKeypadMultiply;

  /// Semantics label for the ÷ (divide) operator key on the calculator keypad.
  ///
  /// In en, this message translates to:
  /// **'Divide'**
  String get txKeypadDivide;

  /// Semantics label for the = key on the calculator keypad that finishes the pending calculation.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get txKeypadEquals;

  /// Semantics label for the % key on the calculator keypad. It turns the number being typed into a percent (200 − 10 % is 180).
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get txKeypadPercent;

  /// Gap day empty card message shown when no transactions exist for the selected day but history exists.
  ///
  /// In en, this message translates to:
  /// **'No transaction'**
  String get homeEmptyDayMessage;

  /// Button shown in SummaryStrip when selectedDay is not today.
  ///
  /// In en, this message translates to:
  /// **'Jump to today'**
  String get homeJumpToToday;

  /// Wave 3 §8. SnackBar text shown after a swipe / overflow delete; the action button is `commonUndo`.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get homeDeleteUndoSnackbar;

  /// Home summary-strip jump button label when selectedDay is already today (button disabled).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeDayLabelToday;

  /// Wave 3 §6, §10. A11y label for the day-nav prev (◀) chevron.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get homeDayNavPrevLabel;

  /// Wave 3 §6, §10. A11y label for the day-nav next (▶) chevron.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get homeDayNavNextLabel;

  /// Transaction form — currency row label.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get txCurrencyLabel;

  /// Transaction currency picker sheet title.
  ///
  /// In en, this message translates to:
  /// **'Pick currency'**
  String get txCurrencyPickerTitle;

  /// Search field hint inside the transaction currency picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Search currencies'**
  String get txCurrencySearchHint;

  /// Confirm button label on the currency-change dialog when a non-zero amount would be cleared.
  ///
  /// In en, this message translates to:
  /// **'Change and Clear'**
  String get txCurrencyChangeConfirmAction;

  /// Amount display placeholder shown after a currency change clears the amount. {code} is the ISO currency code.
  ///
  /// In en, this message translates to:
  /// **'Enter amount in {code}'**
  String txAmountPlaceholderInCurrency(String code);

  /// Empty state shown inside the transaction currency picker when the search filter matches nothing.
  ///
  /// In en, this message translates to:
  /// **'No currencies found'**
  String get txCurrencyPickerNoResults;

  /// Dialog body for the currency-change clear flow triggered from the transaction currency picker (distinct from account-swap flow).
  ///
  /// In en, this message translates to:
  /// **'Changing the currency will clear the current amount or calculation.'**
  String get txCurrencyPickerChangeConfirmBody;

  /// Account tile balance overflow — '+N more' when an account has more than 3 currency groups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {+{count} more} other {+{count} more}}'**
  String accountsBalanceMore(int count);

  /// AppBar title for the dedicated shopping list screen.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get shoppingListScreenTitle;

  /// SnackBar text shown after a shopping-list item is swiped / overflow deleted; pairs with commonUndo as the action label.
  ///
  /// In en, this message translates to:
  /// **'Draft deleted'**
  String get shoppingListDeleteUndoSnackbar;

  /// Swipe-to-delete action label on a shopping-list row.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shoppingListDeleteAction;

  /// Empty state body text on the shopping list screen when no drafts exist.
  ///
  /// In en, this message translates to:
  /// **'No upcoming expenses saved'**
  String get shoppingListScreenEmptyBody;

  /// Empty state CTA and add-button tooltip on the shopping list screen — opens /home/shopping-list/new.
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get shoppingListScreenEmptyCta;

  /// Retry button shown on the shopping list error state.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get shoppingListScreenRetry;

  /// Seeded currency full name. DB nameL10nKey: currency.usd.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get currencyUsd;

  /// Seeded currency full name. DB nameL10nKey: currency.eur.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyEur;

  /// Seeded currency full name. DB nameL10nKey: currency.jpy.
  ///
  /// In en, this message translates to:
  /// **'Japanese Yen'**
  String get currencyJpy;

  /// Seeded currency full name. DB nameL10nKey: currency.twd.
  ///
  /// In en, this message translates to:
  /// **'New Taiwan Dollar'**
  String get currencyTwd;

  /// Seeded currency full name. DB nameL10nKey: currency.cny.
  ///
  /// In en, this message translates to:
  /// **'Chinese Yuan'**
  String get currencyCny;

  /// Seeded currency full name. DB nameL10nKey: currency.hkd.
  ///
  /// In en, this message translates to:
  /// **'Hong Kong Dollar'**
  String get currencyHkd;

  /// Seeded currency full name. DB nameL10nKey: currency.gbp.
  ///
  /// In en, this message translates to:
  /// **'British Pound'**
  String get currencyGbp;

  /// Seeded currency full name. DB nameL10nKey: currency.cad.
  ///
  /// In en, this message translates to:
  /// **'Canadian Dollar'**
  String get currencyCad;

  /// Seeded currency full name. DB nameL10nKey: currency.sgd.
  ///
  /// In en, this message translates to:
  /// **'Singapore Dollar'**
  String get currencySgd;

  /// Seeded currency full name. DB nameL10nKey: currency.aud.
  ///
  /// In en, this message translates to:
  /// **'Australian Dollar'**
  String get currencyAud;

  /// Seeded currency full name. DB nameL10nKey: currency.nzd.
  ///
  /// In en, this message translates to:
  /// **'New Zealand Dollar'**
  String get currencyNzd;

  /// AppBar title for the transaction form when opened in EditShoppingListDraftMode.
  ///
  /// In en, this message translates to:
  /// **'Edit Draft'**
  String get shoppingListEditDraftTitle;

  /// Inline CTA below MemoField in AddTransactionMode — saves the form as a draft. Also the AppBar title of AddShoppingListDraftMode (/home/shopping-list/new).
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get shoppingListAddToListAction;

  /// Secondary inline CTA in EditShoppingListDraftMode — saves the draft without converting.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get shoppingListSaveDraftAction;

  /// Primary inline CTA in EditShoppingListDraftMode — converts the draft to a real transaction.
  ///
  /// In en, this message translates to:
  /// **'Save to transaction'**
  String get shoppingListSaveToTransactionAction;

  /// Inline warning shown in EditShoppingListDraftMode when the draft references an archived account.
  ///
  /// In en, this message translates to:
  /// **'Account is archived — replace before converting'**
  String get shoppingListArchivedAccountWarning;

  /// Inline warning shown in EditShoppingListDraftMode when the draft references an archived category.
  ///
  /// In en, this message translates to:
  /// **'Category is archived — replace before converting'**
  String get shoppingListArchivedCategoryWarning;

  /// SnackBar shown when ShoppingListRepository.insert or .update throws.
  ///
  /// In en, this message translates to:
  /// **'Failed to save draft'**
  String get shoppingListSaveFailedSnackbar;

  /// SnackBar shown when ShoppingListRepository.convertToTransaction throws.
  ///
  /// In en, this message translates to:
  /// **'Failed to convert draft'**
  String get shoppingListConvertFailedSnackbar;

  /// SnackBar shown when EditShoppingListDraftMode cannot resolve the draft by id.
  ///
  /// In en, this message translates to:
  /// **'Draft not found'**
  String get shoppingListDraftNotFoundSnackbar;

  /// SnackBar shown on the shopping list screen after a draft is saved without converting.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get shoppingListSavedDraftSnackbar;

  /// SnackBar shown on the shopping list screen after a draft is converted to a real transaction.
  ///
  /// In en, this message translates to:
  /// **'Draft converted to transaction'**
  String get shoppingListConvertedSnackbar;

  /// Title for the Manage accounts surface (sheet/dialog) and the Settings entry-point row.
  ///
  /// In en, this message translates to:
  /// **'Manage accounts'**
  String get manageAccountsTitle;

  /// CTA button inside the Manage accounts surface to create a new account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get manageAccountsCreateCta;

  /// SnackBar shown after successfully setting an account as default.
  ///
  /// In en, this message translates to:
  /// **'{name} is now the default account.'**
  String manageAccountsSetDefaultSuccess(String name);

  /// SnackBar shown when setting default account fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change default account. Try again.'**
  String get manageAccountsSetDefaultFailed;

  /// Inline error placeholder shown when the Manage accounts body fails to load.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load accounts.'**
  String get manageAccountsLoadError;

  /// Settings tile subtitle suffix when N≥2 active accounts exist. Concatenated after the default name.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ +1 more} other{ +{count} more}}'**
  String manageAccountsTileSubtitleMore(int count);

  /// Settings tile subtitle when zero active accounts exist.
  ///
  /// In en, this message translates to:
  /// **'Add an account'**
  String get manageAccountsTileSubtitleAddCta;

  /// Empty-state body text inside the Manage accounts surface when no accounts exist.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet. Create one to get started.'**
  String get manageAccountsBodyEmpty;

  /// Analysis tab AppBar title
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get analysisTitle;

  /// Idle-state copy under the search icon
  ///
  /// In en, this message translates to:
  /// **'Search memos to find transactions'**
  String get analysisSearchPrompt;

  /// Empty-state copy when query has no matches
  ///
  /// In en, this message translates to:
  /// **'No transactions found'**
  String get analysisNoResults;

  /// Count of matching transactions in a category card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} transaction} other{{count} transactions}}'**
  String analysisTransactionCount(int count);

  /// Header label for the overall sum on the detail page
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get analysisSearchTotal;

  /// User-facing error copy when the search stream errors (Drift error, schema corruption, etc.)
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while searching'**
  String get analysisErrorMessage;

  /// Inline placeholder in the slice drill-down items list when the live emission has zero rows (transient race between selection toggle and stream emit)
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period'**
  String get analysisDrilldownEmpty;

  /// TextButton label below the slice drill-down rows that renders the next page of rows. {count} is how many rows the tap reveals: the page size, or fewer on the last page.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String analysisDrilldownShowMore(int count);

  /// Inline label shown when drill-down converted amounts are derived from stale cached FX rates
  ///
  /// In en, this message translates to:
  /// **'Using last known exchange rates'**
  String get analysisRatesStale;

  /// Settings entry-point label for the recurring rules screen.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get settingsRecurringTile;

  /// Management screen app-bar title.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get recurringRulesTitle;

  /// Empty state heading on the recurring rules screen.
  ///
  /// In en, this message translates to:
  /// **'No recurring rules yet'**
  String get recurringEmptyHeading;

  /// Empty state body on the recurring rules screen.
  ///
  /// In en, this message translates to:
  /// **'Set up a rule for rent, subscriptions, or any expense that repeats. Ledgerly will create a pending transaction for you on the due date.'**
  String get recurringEmptyBody;

  /// Empty state CTA button label.
  ///
  /// In en, this message translates to:
  /// **'Create rule'**
  String get recurringEmptyCta;

  /// FAB tooltip / wide-layout app-bar action label.
  ///
  /// In en, this message translates to:
  /// **'New rule'**
  String get recurringFabNew;

  /// Error state text on the recurring rules screen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your rules.'**
  String get recurringRulesLoadError;

  /// Error state retry button label.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get recurringRulesLoadRetry;

  /// Subtitle on a recurring rule tile showing the next due date.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String recurringTileNextDue(String date);

  /// Paused chip label / semantics text on a paused rule tile.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recurringTilePaused;

  /// Swipe action label.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recurringSwipePause;

  /// Swipe action label.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recurringSwipeResume;

  /// Swipe action label.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get recurringSwipeDelete;

  /// Snackbar after pausing a rule.
  ///
  /// In en, this message translates to:
  /// **'Paused — {ruleName}'**
  String recurringPausedSnack(String ruleName);

  /// Snackbar after resuming a rule. Discloses that periods missed while paused are not back-generated.
  ///
  /// In en, this message translates to:
  /// **'Resumed — {ruleName}, next due {date}. Missed periods are not generated on resume.'**
  String recurringResumedSnack(String ruleName, String date);

  /// Snackbar after deleting a rule.
  ///
  /// In en, this message translates to:
  /// **'Rule deleted'**
  String get recurringDeletedSnack;

  /// Create form app-bar title.
  ///
  /// In en, this message translates to:
  /// **'New rule'**
  String get recurringFormCreateTitle;

  /// Edit form app-bar title.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get recurringFormEditTitle;

  /// Name field placeholder.
  ///
  /// In en, this message translates to:
  /// **'Rule name'**
  String get recurringFormNamePlaceholder;

  /// Frequency dropdown item.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get recurringFrequencyDaily;

  /// Frequency dropdown item.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurringFrequencyWeekly;

  /// Frequency dropdown item.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurringFrequencyMonthly;

  /// Frequency dropdown item.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get recurringFrequencyYearly;

  /// Daily frequency helper text shown under the dropdown.
  ///
  /// In en, this message translates to:
  /// **'Generates one pending transaction every day from today.'**
  String get recurringDailyHelper;

  /// Always-visible hint shown under the day-of-month stepper.
  ///
  /// In en, this message translates to:
  /// **'If the month is shorter, the rule uses the last day of that month.'**
  String get recurringDayOfMonthHint;

  /// Generic field validation copy.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get recurringFieldRequired;

  /// Save action label in create mode.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get recurringSaveCreate;

  /// Save action label in edit mode.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get recurringSaveUpdate;

  /// Snackbar after creating a rule.
  ///
  /// In en, this message translates to:
  /// **'Rule created'**
  String get recurringSavedCreate;

  /// Snackbar after updating a rule.
  ///
  /// In en, this message translates to:
  /// **'Rule updated'**
  String get recurringSavedUpdate;

  /// Destructive button label inside the form.
  ///
  /// In en, this message translates to:
  /// **'Delete rule'**
  String get recurringDeleteRule;

  /// Delete confirmation dialog body.
  ///
  /// In en, this message translates to:
  /// **'Delete this rule? Pending items already generated will remain in Pending Transactions.'**
  String get recurringDeleteConfirm;

  /// Inline notice in the edit form when there are existing pending items.
  ///
  /// In en, this message translates to:
  /// **'You have {count} pending item(s) from this rule. Edits below won\'t change them — approve or skip them on Home.'**
  String recurringEditWillNotAffectPending(int count);

  /// Badge subtitle on a rule tile when its last_error is non-null.
  ///
  /// In en, this message translates to:
  /// **'This rule had a problem on the last sync.'**
  String get recurringRuleHasError;

  /// Snackbar shown when a rule is saved but its inline post-save generation returned `failed`.
  ///
  /// In en, this message translates to:
  /// **'Saved — but the first run hit an issue. We\'ll retry on the next launch.'**
  String get recurringSavedButGenerationFailed;

  /// Section header label for pending approval items on Home
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get homePendingSectionTitle;

  /// Semantics label on the circle approve button
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get homePendingApprove;

  /// Swipe action label for skipping a single occurrence of a pending recurring item. Phrased as 'Skip once' (not 'Skip') to signal that the rule continues to generate next time.
  ///
  /// In en, this message translates to:
  /// **'Skip once'**
  String get homePendingSkip;

  /// Success snackbar after approving a pending item
  ///
  /// In en, this message translates to:
  /// **'Approved — {ruleName}'**
  String homePendingApprovedSnack(String ruleName);

  /// Snackbar shown after a swipe-skip on a pending recurring item. The companion action button uses commonUndo. The copy emphasises 'this occurrence' so users understand the parent rule is unaffected.
  ///
  /// In en, this message translates to:
  /// **'Skipped this occurrence'**
  String get homePendingSkippedSnack;

  /// Error banner when pending items fail to load
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load pending items.'**
  String get homePendingLoadError;

  /// TextButton label that expands the pending section beyond its visible-tile cap. {count} is the number of additional pending items hidden behind the cap.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String homePendingShowMore(int count);

  /// TextButton label that collapses the pending section back to its visible-tile cap.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get homePendingShowFewer;

  /// Screen-reader label for the ≈ prefix on converted amounts. The visible glyph is Unicode; this key is read aloud by accessibility tools.
  ///
  /// In en, this message translates to:
  /// **'approximately'**
  String get approximatelyPrefix;

  /// Suffix after the converted total in AccountTile (e.g. '≈ $1,802.50 total').
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get convertedTotalLabel;

  /// Label on the separator between SummaryStrip's unified converted total and the per-currency fallback groups (for currencies whose rates are not yet cached).
  ///
  /// In en, this message translates to:
  /// **'Unconverted'**
  String get homeSummaryUnconvertedHeader;

  /// Charts period toggle — day
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get chartsPeriodDay;

  /// Charts period toggle — week (default)
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get chartsPeriodWeek;

  /// Charts period toggle — month
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get chartsPeriodMonth;

  /// Charts period toggle — year
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get chartsPeriodYear;

  /// Charts type toggle — expense
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get chartsTypeExpense;

  /// Charts type toggle — income
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get chartsTypeIncome;

  /// Charts dimension toggle — category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get chartsDimensionCategory;

  /// Charts dimension toggle — account
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get chartsDimensionAccount;

  /// Charts dimension toggle — currency
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get chartsDimensionCurrency;

  /// Banner for currency-dimension chart when some FX rates are missing
  ///
  /// In en, this message translates to:
  /// **'Showing original currency amounts'**
  String get chartsMixedCurrencies;

  /// Blocked-state copy for category/account charts when FX rates are missing
  ///
  /// In en, this message translates to:
  /// **'Waiting for exchange rates'**
  String get chartsRatesRequired;

  /// Grand-total label
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get chartsTotal;

  /// Banner shown when ChartsController auto-switched from category to currency on cold-start because FX rates were missing
  ///
  /// In en, this message translates to:
  /// **'Showing by currency — no exchange rates yet for category view.'**
  String get chartsAutoSwitchedToCurrency;

  /// Accessibility prefix announced before pie chart contents
  ///
  /// In en, this message translates to:
  /// **'Pie chart'**
  String get chartsPieChart;

  /// Accessibility prefix announced before bar chart contents
  ///
  /// In en, this message translates to:
  /// **'Bar chart'**
  String get chartsBarChart;

  /// Ribbon shown above a category/account chart when some currencies were dropped because their FX rate was missing. {codes} is a comma-separated currency-code list (e.g. 'EUR, JPY').
  ///
  /// In en, this message translates to:
  /// **'Excluded: {codes} — no exchange rate yet'**
  String chartsExcludedCurrencies(String codes);

  /// Pink badge to the right of the app version at the bottom of Settings when a newer GitHub release exists; tapping offers to download and install the APK in the app.
  ///
  /// In en, this message translates to:
  /// **'new version'**
  String get settingsNewVersionBadge;

  /// SnackBar shown when the system browser cannot open the update download URL.
  ///
  /// In en, this message translates to:
  /// **'Could not open the download link'**
  String get settingsNewVersionOpenFailed;

  /// Title of the dialog shown when the user taps the new-version badge.
  ///
  /// In en, this message translates to:
  /// **'Update to {version}?'**
  String settingsUpdateConfirmTitle(String version);

  /// Body of the update dialog.
  ///
  /// In en, this message translates to:
  /// **'Ledgerly will download about {sizeMb} MB and install the update. Keep Ledgerly open until it finishes. Ledgerly closes while the update installs; open it again afterwards.'**
  String settingsUpdateConfirmBody(String sizeMb);

  /// Confirm button of the update dialog.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get settingsUpdateDownloadAction;

  /// Badge label while the update APK downloads.
  ///
  /// In en, this message translates to:
  /// **'downloading {percent}%'**
  String settingsUpdateDownloading(int percent);

  /// Badge label once the update is downloaded and verified; tapping installs it.
  ///
  /// In en, this message translates to:
  /// **'install'**
  String get settingsUpdateInstall;

  /// Badge label while Android installs the update.
  ///
  /// In en, this message translates to:
  /// **'installing…'**
  String get settingsUpdateInstalling;

  /// SnackBar shown when the system 'Install unknown apps' page opens for Ledgerly.
  ///
  /// In en, this message translates to:
  /// **'Allow Ledgerly to install apps, then tap install.'**
  String get settingsUpdatePermissionNeeded;

  /// SnackBar when the update download fails.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection and try again.'**
  String get settingsUpdateFailedNetwork;

  /// SnackBar when the downloaded APK's SHA-256 does not match the release.
  ///
  /// In en, this message translates to:
  /// **'The download was damaged. Try again.'**
  String get settingsUpdateFailedChecksum;

  /// SnackBar when the APK cannot be saved or installed for lack of space.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage for the update.'**
  String get settingsUpdateFailedStorage;

  /// SnackBar when Android rejects the update because the signing key differs (e.g. a debug build).
  ///
  /// In en, this message translates to:
  /// **'This copy of Ledgerly is signed differently from the release, so it cannot update in place.'**
  String get settingsUpdateFailedSignature;

  /// SnackBar for any other install failure.
  ///
  /// In en, this message translates to:
  /// **'The update could not be installed.'**
  String get settingsUpdateFailedGeneric;

  /// SnackBar action on update failures: opens the APK download in the system browser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get settingsUpdateOpenInBrowser;

  /// Settings Data Management-section tile that opens the CSV import screen.
  ///
  /// In en, this message translates to:
  /// **'Import from CSV'**
  String get settingsImportCsvTile;

  /// CSV import screen app-bar title.
  ///
  /// In en, this message translates to:
  /// **'Import from CSV'**
  String get csvImportTitle;

  /// CSV import intro text on the idle screen. Fortune City (記帳城市) and Ledgerly's own CSV export are the supported formats.
  ///
  /// In en, this message translates to:
  /// **'Import transactions exported from Fortune City or Ledgerly.'**
  String get csvImportIntro;

  /// Privacy note under the CSV import intro.
  ///
  /// In en, this message translates to:
  /// **'The file is read on this device only. Nothing is uploaded.'**
  String get csvImportPrivacyNote;

  /// Button that opens the system file picker for a CSV file.
  ///
  /// In en, this message translates to:
  /// **'Choose CSV file'**
  String get csvImportChooseFile;

  /// Shown with a spinner while the picked CSV file is parsed and matched.
  ///
  /// In en, this message translates to:
  /// **'Reading file…'**
  String get csvImportReading;

  /// CSV import failure: the file bytes are not valid UTF-8.
  ///
  /// In en, this message translates to:
  /// **'This file is not UTF-8 text.'**
  String get csvImportErrorNotUtf8;

  /// CSV import failure: no header or no data rows.
  ///
  /// In en, this message translates to:
  /// **'This file has no transactions.'**
  String get csvImportErrorEmpty;

  /// CSV import failure: required header columns are missing. {columns} is a comma-separated list of the CSV header names (e.g. 'Amount, Currency').
  ///
  /// In en, this message translates to:
  /// **'Missing columns: {columns}'**
  String csvImportErrorMissingColumns(String columns);

  /// CSV import failure: the text is not valid CSV (e.g. an unterminated quote).
  ///
  /// In en, this message translates to:
  /// **'This file could not be read as CSV.'**
  String get csvImportErrorParse;

  /// CSV import failure: reading the picked file, or the data to match it against, failed unexpectedly.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read.'**
  String get csvImportErrorRead;

  /// CSV import failure: writing the import failed and was rolled back.
  ///
  /// In en, this message translates to:
  /// **'Import failed. Nothing was imported.'**
  String get csvImportErrorCommit;

  /// Button on the CSV import failure state that opens the file picker again.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get csvImportChooseAnother;

  /// Note in the CSV import preview warning that imported history changes account balances.
  ///
  /// In en, this message translates to:
  /// **'Imported transactions change the balances of the accounts they go into.'**
  String get csvImportBalanceNote;

  /// CSV import preview section header for account resolutions.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get csvImportSectionAccounts;

  /// CSV import preview section header for category resolutions.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get csvImportSectionCategories;

  /// CSV import preview section header for duplicate and invalid rows.
  ///
  /// In en, this message translates to:
  /// **'Skipped rows'**
  String get csvImportSectionSkipped;

  /// Row count shown next to a CSV account or category value in the import preview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String csvImportRowCount(int count);

  /// CSV import preview: an account value needs the user's decision before importing.
  ///
  /// In en, this message translates to:
  /// **'Choose where these go'**
  String get csvImportAccountNeedsChoice;

  /// CSV import preview: the account value matched an account-type label rather than an account name.
  ///
  /// In en, this message translates to:
  /// **'Matched by account type'**
  String get csvImportAccountMatchedByType;

  /// Badge on a CSV import preview entry that will be created on import.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get csvImportNewBadge;

  /// CSV import decision sheet: option header for picking an existing account.
  ///
  /// In en, this message translates to:
  /// **'Use an existing account'**
  String get csvImportAccountUseExisting;

  /// CSV import decision sheet: an archived account offered as a target. {name} is the account name.
  ///
  /// In en, this message translates to:
  /// **'{name} (archived)'**
  String csvImportAccountArchived(String name);

  /// CSV import: create a new account of an existing account type. {name} is the CSV account value, {type} the account type's display name.
  ///
  /// In en, this message translates to:
  /// **'Create account \"{name}\" ({type})'**
  String csvImportAccountCreate(String name, String type);

  /// CSV import: create a new account type and an account, both named after the CSV account value {name}.
  ///
  /// In en, this message translates to:
  /// **'Create account type and account \"{name}\"'**
  String csvImportAccountCreateWithType(String name);

  /// CSV import preview sub-header for CSV categories that map to existing categories.
  ///
  /// In en, this message translates to:
  /// **'Will use existing'**
  String get csvImportCategoriesExisting;

  /// CSV import preview sub-header for CSV categories that will be created.
  ///
  /// In en, this message translates to:
  /// **'Will be created'**
  String get csvImportCategoriesNew;

  /// CSV import preview: number of rows already in the database.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row already exists and will be skipped} other{{count} rows already exist and will be skipped}}'**
  String csvImportDuplicates(int count);

  /// CSV import preview: number of malformed rows that will be skipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invalid row will be skipped} other{{count} invalid rows will be skipped}}'**
  String csvImportInvalidRows(int count);

  /// CSV import preview: shown instead of the Import button label when no rows would be inserted.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to import'**
  String get csvImportNothingToImport;

  /// One skipped CSV row: its 1-based line number and a localized reason. Never shows field values.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {reason}'**
  String csvImportRowErrorLine(int line, String reason);

  /// CSV row error reason: the row has too few fields.
  ///
  /// In en, this message translates to:
  /// **'missing fields'**
  String get csvImportReasonColumnCount;

  /// CSV row error reason: the Account field is blank.
  ///
  /// In en, this message translates to:
  /// **'empty account'**
  String get csvImportReasonEmptyAccount;

  /// CSV row error reason: the Category field is blank.
  ///
  /// In en, this message translates to:
  /// **'empty category'**
  String get csvImportReasonEmptyCategory;

  /// CSV row error reason: the Amount is not a plain positive decimal or is too large.
  ///
  /// In en, this message translates to:
  /// **'invalid amount'**
  String get csvImportReasonInvalidAmount;

  /// CSV row error reason: the Amount rounds to zero.
  ///
  /// In en, this message translates to:
  /// **'amount must be greater than 0'**
  String get csvImportReasonZeroAmount;

  /// CSV row error reason: the Currency code is not supported. {code} is the code from the file.
  ///
  /// In en, this message translates to:
  /// **'unknown currency {code}'**
  String csvImportReasonUnknownCurrency(String code);

  /// CSV row error reason: Recorded At (Fortune City) or date / created_at (Ledgerly export) is not a valid date and time.
  ///
  /// In en, this message translates to:
  /// **'invalid date'**
  String get csvImportReasonInvalidDate;

  /// CSV row error reason: the type column of a Ledgerly export is neither expense nor income.
  ///
  /// In en, this message translates to:
  /// **'invalid type'**
  String get csvImportReasonInvalidType;

  /// CSV import preview: confirm button that writes the import.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 transaction} other{Import {count} transactions}}'**
  String csvImportConfirm(int count);

  /// Shown with a spinner while the CSV import is written.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get csvImportImporting;

  /// CSV import result title.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get csvImportDoneTitle;

  /// CSV import result: number of transactions inserted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 transaction} other{Imported {count} transactions}}'**
  String csvImportDoneImported(int count);

  /// CSV import result: number of accounts and categories created.
  ///
  /// In en, this message translates to:
  /// **'Created {accounts} accounts and {categories} categories'**
  String csvImportDoneCreated(int accounts, int categories);

  /// CSV import result: number of rows skipped as duplicates and as invalid.
  ///
  /// In en, this message translates to:
  /// **'Skipped {duplicates} duplicates and {invalid} invalid rows'**
  String csvImportDoneSkipped(int duplicates, int invalid);

  /// CSV import result button that returns to Settings.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get csvImportDone;

  /// Settings section header for CSV import and export, Google Drive backup and the pending transactions list.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get settingsSectionDataManagement;

  /// Settings Data Management-section tile that opens the CSV export screen.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get settingsExportDataTile;

  /// CSV export screen app-bar title.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get csvExportTitle;

  /// Settings Data Management-section tile that opens the pending transactions screen. A red dot beside it shows while any pending row awaits approval.
  ///
  /// In en, this message translates to:
  /// **'Pending transactions'**
  String get settingsPendingTransactionsTile;

  /// Screen-reader label of the red dot on the Settings Pending transactions tile, read after the tile title while any pending row awaits approval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get settingsPendingTransactionsDotSemantics;

  /// Pending transactions screen app-bar title. The screen lists every pending recurring row, from every day.
  ///
  /// In en, this message translates to:
  /// **'Pending transactions'**
  String get pendingTransactionsTitle;

  /// Pending transactions screen message when no rows await approval.
  ///
  /// In en, this message translates to:
  /// **'No pending transactions.'**
  String get pendingTransactionsEmpty;

  /// CSV export screen explanation above the date range.
  ///
  /// In en, this message translates to:
  /// **'Export your transactions to a CSV file. You choose where to save it.'**
  String get csvExportIntro;

  /// CSV export warning under the intro: the saved file is portable, unencrypted data.
  ///
  /// In en, this message translates to:
  /// **'The file is not encrypted. Anyone who has it can read your transactions.'**
  String get csvExportPrivacyNote;

  /// CSV export screen message when the ledger has no transactions.
  ///
  /// In en, this message translates to:
  /// **'There are no transactions to export.'**
  String get csvExportEmpty;

  /// CSV export screen label of the tile that opens the date range picker.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get csvExportRange;

  /// CSV export screen button that resets the range to every transaction's dates.
  ///
  /// In en, this message translates to:
  /// **'Use full range'**
  String get csvExportFullRange;

  /// CSV export screen button that builds the file and opens the save dialog.
  ///
  /// In en, this message translates to:
  /// **'Export to CSV'**
  String get csvExportButton;

  /// CSV export result: number of transactions written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Exported 1 transaction} other{Exported {count} transactions}}'**
  String csvExportDone(int count);

  /// CSV export failure message.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export. Please try again.'**
  String get csvExportFailed;

  /// CSV export message when the chosen range holds no transactions; no file is saved.
  ///
  /// In en, this message translates to:
  /// **'There are no transactions in this date range.'**
  String get csvExportNoneInRange;

  /// Settings Data Management tile that opens the Google Drive backup screen.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup'**
  String get settingsBackupTile;

  /// Google Drive backup screen title.
  ///
  /// In en, this message translates to:
  /// **'Google Drive backup'**
  String get backupTitle;

  /// Backup screen introduction.
  ///
  /// In en, this message translates to:
  /// **'Back up all your Ledgerly data to your own Google Drive, then restore it on this or another device.'**
  String get backupIntro;

  /// Backup screen note, shown before connecting, that the app only asks for its own hidden Drive app data folder.
  ///
  /// In en, this message translates to:
  /// **'Ledgerly can only open its own backup files. It cannot see your other Drive files.'**
  String get backupScopeNote;

  /// Backup screen privacy warning: backups are not encrypted.
  ///
  /// In en, this message translates to:
  /// **'The backup is not encrypted. It is stored in your Google account, and anyone who can sign in to that account can restore it.'**
  String get backupPrivacyNote;

  /// Backup screen section header above the connected Google account.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get backupSectionAccount;

  /// Backup screen button that signs in to Google and grants Drive access.
  ///
  /// In en, this message translates to:
  /// **'Connect Google account'**
  String get backupConnect;

  /// Backup screen message when this device is connected but its Google access is missing or belongs to another account.
  ///
  /// In en, this message translates to:
  /// **'Ledgerly can no longer reach your Google Drive. Reconnect to keep backing up.'**
  String get backupReconnectNeeded;

  /// Backup screen button that connects the Google account again.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get backupReconnect;

  /// Backup screen button, and its confirm action, that disconnects this device from the Google account.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get backupDisconnect;

  /// Title of the dialog that confirms Disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Google account?'**
  String get backupDisconnectConfirmTitle;

  /// Body of the Disconnect confirm. Names the Google Account's linked apps page as Google's help center does.
  ///
  /// In en, this message translates to:
  /// **'Backups stop on this device only. Other devices and the backups in your Google Drive are not affected. To remove Ledgerly\'s access on every device, remove it on your Google Account\'s linked apps page.'**
  String get backupDisconnectConfirmBody;

  /// Backup screen section header above the automatic backup frequency.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get backupSectionAutomatic;

  /// Automatic backup frequency option: no automatic backups.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get backupFrequencyOff;

  /// Automatic backup frequency option: once a day.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get backupFrequencyDaily;

  /// Automatic backup frequency option: once a week.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get backupFrequencyWeekly;

  /// Caption under the automatic backup frequency options.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups run while Ledgerly is open.'**
  String get backupAutomaticNote;

  /// Backup screen button that starts a backup.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// Backup screen message while a backup runs.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backupBackingUp;

  /// This device's last backup in Google Drive. {date} is its local date and time; {sizeMb} is its size in megabytes with one decimal.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date} · {sizeMb} MB'**
  String backupLastBackup(String date, String sizeMb);

  /// Shown on the Backup screen, and as the Settings tile subtitle while automatic backup is on, when this device has no backup.
  ///
  /// In en, this message translates to:
  /// **'This device has no backup yet.'**
  String get backupNoBackupYet;

  /// Settings tile subtitle when automatic backup is on and this device's last backup is at least twice the period old. {days} is always 2 or more.
  ///
  /// In en, this message translates to:
  /// **'Last backup {days} days ago'**
  String backupTileOverdue(int days);

  /// Backup screen section header above the list of backups in the connected account.
  ///
  /// In en, this message translates to:
  /// **'Backups in Google Drive'**
  String get backupSectionList;

  /// Backup screen message when the connected account has no backups.
  ///
  /// In en, this message translates to:
  /// **'There are no backups in this Google account yet.'**
  String get backupListEmpty;

  /// Backup screen message when the connected account's backups could not be listed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Google Drive.'**
  String get backupLoadFailed;

  /// Backup screen button that lists the backups again after a failure.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get backupRetry;

  /// Backup list label on a backup made by this device.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get backupThisDevice;

  /// Backup list row details. {platform} is Android or iOS; {version} is the app version that made the backup; {sizeMb} is its size in megabytes with one decimal.
  ///
  /// In en, this message translates to:
  /// **'{platform} · Ledgerly {version} · {sizeMb} MB'**
  String backupEntryDetails(String platform, String version, String sizeMb);

  /// Backup list row line when a newer Ledgerly made the backup, so this version cannot restore it.
  ///
  /// In en, this message translates to:
  /// **'Update Ledgerly to restore this backup'**
  String get backupEntryNeedsUpdate;

  /// Backup list action, and confirm action, that restores a backup.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestore;

  /// Title of the dialog that confirms a restore.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get backupRestoreConfirmTitle;

  /// Body of the restore confirm. {date} is the backup's local date and time.
  ///
  /// In en, this message translates to:
  /// **'All data on this device will be replaced by the backup from {date}. This cannot be undone. Ledgerly restarts when it finishes.'**
  String backupRestoreConfirmBody(String date);

  /// Title of the dialog, shown after Connect or Reconnect, that offers to restore the account's newest backup.
  ///
  /// In en, this message translates to:
  /// **'Restore from Google Drive?'**
  String get backupRestoreOfferTitle;

  /// Body of the restore offer after Connect. {date} is the backup's local date and time; {platform} is Android or iOS; {version} is the app version that made it.
  ///
  /// In en, this message translates to:
  /// **'This Google account has a backup from {date} ({platform} · Ledgerly {version}). Restore it? All data on this device will be replaced, and Ledgerly restarts when it finishes.'**
  String backupRestoreOfferBody(String date, String platform, String version);

  /// Backup screen message while a restore downloads and checks the backup.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get backupRestoring;

  /// Snackbar after a Restore, Delete or Disconnect confirm, when an automatic backup started while the dialog was open; nothing was done.
  ///
  /// In en, this message translates to:
  /// **'A backup is running. Try again when it finishes.'**
  String get backupBusy;

  /// Snackbar on the first screen after a restore failed at startup and Ledgerly put the previous database back.
  ///
  /// In en, this message translates to:
  /// **'Restore failed. Your previous data was kept.'**
  String get backupRestoreFailedSnackbar;

  /// Title of the dialog that confirms deleting a backup from Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Delete this backup?'**
  String get backupDeleteConfirmTitle;

  /// Body of the delete confirm. {date} is the backup's local date and time.
  ///
  /// In en, this message translates to:
  /// **'The backup from {date} will be deleted from your Google Drive. This cannot be undone.'**
  String backupDeleteConfirmBody(String date);

  /// Backup screen message when a backup command failed for lack of a connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Try again when you\'re online.'**
  String get backupFailedNoNetwork;

  /// Backup screen message when the Google account has no storage left for the backup.
  ///
  /// In en, this message translates to:
  /// **'Your Google storage is full. Free up space, then try again.'**
  String get backupFailedStorageFull;

  /// Backup screen message when a restore found a backup from a newer database version, or with a setting only a newer version can read.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of Ledgerly. Update Ledgerly, then try again.'**
  String get backupFailedNewerSchema;

  /// Backup screen message when a backup or restore file failed its integrity checks.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged. Nothing was changed.'**
  String get backupFailedCorrupt;

  /// Summary card net line label for the Day period.
  ///
  /// In en, this message translates to:
  /// **'Net today'**
  String get chartsNetToday;

  /// Summary card net line label for the Week period.
  ///
  /// In en, this message translates to:
  /// **'Net this week'**
  String get chartsNetThisWeek;

  /// Summary card net line label for the Month period.
  ///
  /// In en, this message translates to:
  /// **'Net this month'**
  String get chartsNetThisMonth;

  /// Summary card net line label for the Year period.
  ///
  /// In en, this message translates to:
  /// **'Net this year'**
  String get chartsNetThisYear;

  /// Summary card net line label for the All period.
  ///
  /// In en, this message translates to:
  /// **'Net all time'**
  String get chartsNetAllTime;

  /// Period navigator caption under the date label when the Day period shows the current day.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chartsCaptionToday;

  /// Period navigator caption under the date label when the Week period shows the current week.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get chartsCaptionThisWeek;

  /// Period navigator caption under the date label when the Month period shows the current month.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get chartsCaptionThisMonth;

  /// Period navigator caption under the date label when the Year period shows the current year.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get chartsCaptionThisYear;

  /// Analysis breakdown card title while the Expense type is selected.
  ///
  /// In en, this message translates to:
  /// **'Expense breakdown'**
  String get chartsBreakdownExpense;

  /// Analysis breakdown card title while the Income type is selected.
  ///
  /// In en, this message translates to:
  /// **'Income breakdown'**
  String get chartsBreakdownIncome;

  /// Donut centre caption: the period's expense total, with no account filter.
  ///
  /// In en, this message translates to:
  /// **'Total expense'**
  String get chartsTotalExpense;

  /// Donut centre caption: the period's income total, with no account filter.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get chartsTotalIncome;

  /// Donut centre caption while one account is filtered: that account's expense total. {account} is the account name.
  ///
  /// In en, this message translates to:
  /// **'{account} expense'**
  String chartsAccountExpense(String account);

  /// Donut centre caption while one account is filtered: that account's income total. {account} is the account name.
  ///
  /// In en, this message translates to:
  /// **'{account} income'**
  String chartsAccountIncome(String account);

  /// Donut centre line while a slice is selected: its share of the expense total. {percent} is a formatted percentage such as '12.5%'.
  ///
  /// In en, this message translates to:
  /// **'{percent} of expense'**
  String chartsShareOfExpense(String percent);

  /// Donut centre line while a slice is selected: its share of the income total. {percent} is a formatted percentage such as '12.5%'.
  ///
  /// In en, this message translates to:
  /// **'{percent} of income'**
  String chartsShareOfIncome(String percent);

  /// Donut centre line: number of categories in the breakdown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} category} other{{count} categories}}'**
  String chartsCategoryCount(int count);

  /// Donut centre line: number of accounts in the breakdown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} account} other{{count} accounts}}'**
  String chartsAccountCount(int count);

  /// Donut centre line: number of currencies in the breakdown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} currency} other{{count} currencies}}'**
  String chartsCurrencyCount(int count);

  /// Trend card title for daily expense bars (Week and Month periods).
  ///
  /// In en, this message translates to:
  /// **'Daily spending'**
  String get chartsTrendDailySpending;

  /// Trend card title for monthly expense bars (Year and All periods).
  ///
  /// In en, this message translates to:
  /// **'Monthly spending'**
  String get chartsTrendMonthlySpending;

  /// Trend card title for daily income bars (Week and Month periods).
  ///
  /// In en, this message translates to:
  /// **'Daily income'**
  String get chartsTrendDailyIncome;

  /// Trend card title for monthly income bars (Year and All periods).
  ///
  /// In en, this message translates to:
  /// **'Monthly income'**
  String get chartsTrendMonthlyIncome;

  /// Trend card average line legend for daily bars. {amount} is a formatted money amount.
  ///
  /// In en, this message translates to:
  /// **'Avg {amount} / day'**
  String chartsAvgPerDay(String amount);

  /// Trend card average line legend for monthly bars. {amount} is a formatted money amount.
  ///
  /// In en, this message translates to:
  /// **'Avg {amount} / month'**
  String chartsAvgPerMonth(String amount);

  /// Hint text of the collapsible memo search field in the Analysis app bar.
  ///
  /// In en, this message translates to:
  /// **'Search memos'**
  String get analysisSearchHint;

  /// Tooltip and semantics label of the Analysis app-bar button that opens the memo search field.
  ///
  /// In en, this message translates to:
  /// **'Search memos'**
  String get analysisSearchOpen;

  /// Tooltip and semantics label of the button that closes the Analysis memo search field.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get analysisSearchClose;

  /// Account filter value meaning no account filter: the app-bar pill label and the first row of the account sheet.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get chartsAllAccounts;

  /// Semantics label of the Analysis app-bar account filter button. {label} is the account name or 'All accounts'.
  ///
  /// In en, this message translates to:
  /// **'Account filter: {label}'**
  String chartsAccountFilterLabel(String label);

  /// Account sheet title.
  ///
  /// In en, this message translates to:
  /// **'Filter by account'**
  String get chartsFilterByAccount;

  /// Account sheet subtitle. {period} is the selected period's label, such as 'November 2026'.
  ///
  /// In en, this message translates to:
  /// **'Filters the whole page · {period}'**
  String chartsFilterSheetSubtitle(String period);

  /// Analysis period track segment that shows every transaction (all time).
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chartsPeriodAll;

  /// Period navigator label for the All period.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get chartsAllTime;

  /// Transactions card bridge button, shown in the Account dimension; tapping it filters the page by that account and switches to the Category dimension. {account} is the account name.
  ///
  /// In en, this message translates to:
  /// **'See categories in {account}'**
  String chartsSeeCategoriesIn(String account);

  /// Semantics label of the trend card's slice filter chip; tapping it clears the slice selection. {label} is the slice name.
  ///
  /// In en, this message translates to:
  /// **'Showing {label} only. Clear filter'**
  String chartsClearSliceFilter(String label);

  /// Tooltip and semantics label of the button that closes the transactions card.
  ///
  /// In en, this message translates to:
  /// **'Close transactions'**
  String get chartsCloseTransactions;

  /// Breakdown card empty-state title when the period has no expense and no account filter is set.
  ///
  /// In en, this message translates to:
  /// **'No expense in this period'**
  String get chartsEmptyTitleExpense;

  /// Breakdown card empty-state title when the period has no income and no account filter is set.
  ///
  /// In en, this message translates to:
  /// **'No income in this period'**
  String get chartsEmptyTitleIncome;

  /// Breakdown card empty-state title when the filtered account has no expense in the period. {account} is the account name.
  ///
  /// In en, this message translates to:
  /// **'No expense on {account} in this period'**
  String chartsEmptyTitleAccountExpense(String account);

  /// Breakdown card empty-state title when the filtered account has no income in the period. {account} is the account name.
  ///
  /// In en, this message translates to:
  /// **'No income on {account} in this period'**
  String chartsEmptyTitleAccountIncome(String account);

  /// Breakdown card empty-state body when no account filter is set. {type} is the other type's label ('Expense' or 'Income').
  ///
  /// In en, this message translates to:
  /// **'Switch to {type} or pick another period.'**
  String chartsEmptySwitchType(String type);

  /// Breakdown card empty-state body when an account filter is set.
  ///
  /// In en, this message translates to:
  /// **'Pick another account or period.'**
  String get chartsEmptyPickAnother;

  /// Tooltip and screen-reader name of the Analysis period navigator's previous (left chevron) button.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get chartsPreviousPeriod;

  /// Tooltip and screen-reader name of the Analysis period navigator's next (right chevron) button.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get chartsNextPeriod;

  /// Period picker title on the Day period; also the start of the navigator label's screen-reader name.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get chartsPickDay;

  /// Period picker title on the Week period; also the start of the navigator label's screen-reader name.
  ///
  /// In en, this message translates to:
  /// **'Choose a week'**
  String get chartsPickWeek;

  /// Period picker title on the Month period; also the start of the navigator label's screen-reader name.
  ///
  /// In en, this message translates to:
  /// **'Choose a month'**
  String get chartsPickMonth;

  /// Period picker title on the Year period; also the start of the navigator label's screen-reader name.
  ///
  /// In en, this message translates to:
  /// **'Choose a year'**
  String get chartsPickYear;

  /// Period picker subtitle. {period} is the selected period's label, such as 'Oct 26–Nov 1, 2026'.
  ///
  /// In en, this message translates to:
  /// **'Selected: {period}'**
  String chartsPickerSelected(String period);

  /// Screen-reader name of the Analysis period label button that opens the period picker. {title} is the picker title, such as 'Choose a week'; {period} is the selected period's label.
  ///
  /// In en, this message translates to:
  /// **'{title}. Selected: {period}'**
  String chartsPickerOpenLabel(String title, String period);

  /// Period picker Weeks view: short header of the week-number column.
  ///
  /// In en, this message translates to:
  /// **'Wk'**
  String get chartsPickerWeekColumn;

  /// Period picker Weeks view: a row's ISO 8601 week number, such as 'W43'.
  ///
  /// In en, this message translates to:
  /// **'W{week}'**
  String chartsPickerWeekNumber(int week);

  /// Screen-reader name of a period picker week row. {week} is the ISO 8601 week number; {range} is the week's label, such as 'Oct 19–Oct 25, 2026'.
  ///
  /// In en, this message translates to:
  /// **'Week {week}, {range}'**
  String chartsPickerWeekRow(int week, String range);

  /// Screen-reader name of the period picker's browse title in the Days and Weeks views; tapping it shows the months. {month} is the browsed month, such as 'October 2026'.
  ///
  /// In en, this message translates to:
  /// **'Choose month, showing {month}'**
  String chartsPickerChooseMonth(String month);

  /// Screen-reader name of the period picker's browse title in the Months view; tapping it shows the years. {year} is the browsed year, such as '2026'.
  ///
  /// In en, this message translates to:
  /// **'Choose year, showing {year}'**
  String chartsPickerChooseYear(String year);

  /// Period picker browse bar: button that shows the previous month (Days and Weeks views).
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get chartsPickerPreviousMonth;

  /// Period picker browse bar: button that shows the next month (Days and Weeks views).
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get chartsPickerNextMonth;

  /// Period picker browse bar: button that shows the previous year (Months view).
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get chartsPickerPreviousYear;

  /// Period picker browse bar: button that shows the next year (Months view).
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get chartsPickerNextYear;

  /// Period picker footnote. {date} is the earliest transaction's date, such as 'Jan 6, 2025'.
  ///
  /// In en, this message translates to:
  /// **'Records start {date}.'**
  String chartsPickerRecordsStart(String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
