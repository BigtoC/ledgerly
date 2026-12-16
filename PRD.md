# Ledgerly — Expense Tracker App PRD

## Overview

Ledgerly is a local-first mobile expense tracker built with Flutter. It is aimed at people who want a private, non-gamified replacement for Fortune City-style manual logging without bank sync or setup-heavy finance workflows. The product promise for v1 is simple: log an expense or income in a few taps, review recent activity quickly, and keep the app understandable.

- **Platforms:** Android-first, iOS supported
- **Framework:** Flutter (latest stable)
- **Design system:** Material Design 3 with custom theming
- **Languages:** English, Traditional Chinese (zh-TW), Simplified Chinese (zh-CN)
- **Target user:** People who prefer manual expense tracking over automation-heavy finance apps
- **Product wedge:** Fast local-first entry with seeded defaults and no sign-in requirement
- **MVP non-goals:** Bank sync, credit-card payoff flows, account transfers, automatic FX price fetching / auto-conversion, charts, budgets, cloud sync, wallet transaction sync. Recurring transaction rules ship as Phase 2 — see *recurring_rules* table.

---

## Project Status (as of 2026-10-30)

**MVP — Complete.** All MVP features have shipped: manual entry, seeded + custom categories, multi-account / multi-currency, shopping list drafts, splash screen, theming, l10n.

**Phase 2 — In progress.** Shipped slices on `main`: **Recurring transactions** + Home pending approval (2026-05-08; see [`recurring_rules`](#recurring_rules-phase-2--shipped-2026-05-08) table), **Transaction search** (2026-05-10), **Extended multi-currency conversion** (2026-05-17), **Basic charts** — pie + daily bar (2026-05-20), **Chart slice drill-down** (2026-05-22) — coordinated pie/legend/bar selection plus a per-slice items list with edit, delete + 4 s undo, FX-converted/original amount split, and stale-rate notice. Selection identity lives in the analysis layer as a sealed `SelectedSlice` (category | account | currency); the repository boundary stays filter-based via `{categoryId, accountId, currencyCode}` arguments. **CSV import** (2026-10-30) — `/settings/import` previews a Fortune City export, or Ledgerly's own CSV export (#70), told apart by the header (account and category matching, duplicate and invalid-row skipping) and writes it in one Drift transaction; see the `transactions` table note on imported `created_at`. **CSV export** (2026-10-30) — `/settings/export` writes the transactions of a chosen date range (all by default) to a CSV the user saves through the system save dialog. Remaining Phase 2 work: wallet sync (Ankr integration), credit-card / transfer flows.

Inline `# Phase 2` annotations throughout the rest of the document mark code paths and surfaces that have **not** yet shipped. The recurring-rules slice is the canonical example of how a Phase 2 feature lands: data layer first (DAOs, repos, migration), then a use case in `lib/domain/use_cases/`, then UI.

---

## Phased Roadmap

### MVP — Complete (shipped 2026-05-08)
- Fast manual expense/income recording
- Seeded categories
- Optional custom categories
- Multiple manual accounts with user-extensible account types (Cash, Investment seeded; users can add more)
- Base multi-currency support with configurable default currency
- Transaction memos
- **Shopping list drafts** — capture future expenses as drafts from the Add Transaction form; review, edit, and convert drafts to real transactions from the Home shopping-cart button
- Light/dark theme
- English, Traditional Chinese, Simplified Chinese UI
- **Splash screen with configurable day counter** — standalone feature, hnotes-style visual design

### Phase 2 — In progress
- **[Shipped 2026-05-08] Recurring transactions** — auto-generate pending transactions for user approval on a daily/weekly/monthly/yearly schedule. Rule management UI lives at `/settings/recurring`. Approval UI on Home is the next Phase 2 milestone.
- **[Shipped 2026-05-08] Pending-row approval on Home** — the inline approve/skip affordance for recurring (and later blockchain) pending rows. Repository + use case shipped in the recurring slice; Home UI extension is next.
- **[Shipped 2026-11-11]** Pending transactions page — Settings → Data Management → Pending transactions (`/settings/pending`) lists every pending row from every day with Home's approve and swipe-to-skip actions. A red dot on the tile shows while any pending row awaits approval.
- **[Shipped 2026-05-20]** Basic charts (pie, bar)
- **[Shipped 2026-05-22]** Chart slice drill-down — tap a pie slice or legend row to refilter the bar chart and render a per-slice items list (tap-to-edit, action-tap delete + 4 s undo, FX-converted primary amount beside original booked amount, "using last known exchange rates" notice when cached rates exceed 1 h). Selection identity lives in the analysis layer as a sealed `SelectedSlice` (category | account | currency); the repository boundary stays filter-based via `{categoryId, accountId, currencyCode}` arguments.
- **[Shipped 2026-05-10]** Transaction search
- **[Shipped 2026-05-17]** Extended multi-currency — fetch currency prices and auto-convert balances, summaries, and charts to the user's default currency
- **[Shipped 2026-10-30]** Fortune City CSV import — Settings → Import from CSV picks a Fortune City export, matches its accounts and categories against existing rows and every locale's labels, skips duplicates and invalid rows, and imports the rest in one transaction after a preview.
  - The same screen also imports Ledgerly's own CSV export (#70). The parser picks the format whose required columns the header has more of. Ledgerly rows keep the currency's full precision, the `date` column's day and `created_at`, and lose the export's formula-escape `'`. Their categories match only within the file's `type`, so the plan and preview key categories by (value, type); a missing one is created with that type.
  - Duplicates (#140): a Ledgerly row whose `id` is a UUID is a duplicate when that uuid is already stored, even if the stored row was edited since (the device's copy wins; nothing is merged), or when an earlier row in the file has it. Every other row, including a Ledgerly row with an integer `id` (exports made before schema v8) and every Fortune City row, is a duplicate when its signature matches a stored row: `created_at` to the second, amount, currency and memo, counted as a multiset. A row with an unknown uuid also goes through the signature check, so rows imported before v8 are not duplicated, and a stored row matched by uuid is left out of it. An inserted row keeps the file's uuid, or gets a new one.

### Phase 3
- **[Pending]** Detailed monthly summary
- **[Pending]** Wallet transaction sync** — EVM wallet addresses linked to accounts, Ankr API integration, pending transaction review/approve/reject flow
- **[Pending]** Budget management (weekly/monthly/yearly)
- **[Shipped 2026-10-30]** Data export (CSV) — Settings → Data Management → Export data writes the transactions of a chosen date range (every transaction by default) to a UTF-8 CSV (`id, date, type, amount, currency, category, account, memo, created_at, updated_at`; `id` holds the transaction's `uuid`; decimal amounts, category and account names, local ISO 8601 times with offset; no `amount_formula`) and saves it through the system save dialog (Android opens in Downloads; iOS uses the Files picker).
- **[Shipped 2026-11-25]** Cloud backup ([#157](https://github.com/BigtoC/ledgerly/issues/157)) — opt-in backup and restore of the whole database to the user's own Google Drive, modelled on WhatsApp's chat backup. No sync. See [Cloud Backup](#cloud-backup-phase-3--shipped-2026-11-25).

### Future (Good to Have)
- App lock / password protection
- Home screen widgets
- Background periodic wallet sync
- Address-level ignore rules for spam token transfers

---

## Architecture

Ledgerly uses a strict 3-layer architecture: a **Data** layer (SSOT), a **Domain** layer (Freezed domain models, plus use cases that coordinate several repositories), and a **UI** layer organized feature-first into view models and views. Each layer may only communicate with the layer directly adjacent to it.

### Core Principles

- **Separation of Concerns** — UI rendering, business logic, and data access live in distinct layers
- **Single Source of Truth** — Repositories own all data; no other layer may mutate it
- **Unidirectional Data Flow** — State flows down (Data → UI), events flow up (UI → Data)
- **UI as a Function of State** — Every screen renders from an immutable state object; widgets never hold business state

### Layer Boundaries (Forbidden Imports)

| Layer                                                                                     | May import                                                                         | Must not import                                                                                                                   | Rule                                    |
|-------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------|
| Views and other UI files (`ui/**`, except the theme, controllers and `*_providers.dart`)  | Own controller and state, domain models, `core/`, `ui/core/`, UI primitives        | Anything in `data/` (repositories, services, seed, `AppDatabase`, Drift tables, DAOs), use cases, Drift, platform and I/O plugins | `widgets_forbid_data_internals`         |
| Controllers (`view_models/*_controller.dart`, `*_providers.dart` of a slice or sub-slice) | Repositories, use cases, domain models                                             | `AppDatabase`, services, seed, Drift tables, DAOs, platform and I/O plugins                                                       | `controllers_forbid_db_and_services`    |
| Use cases (`domain/use_cases/*.dart`) and seed (`data/seed/`)                             | Repositories, services, domain models, `AppDatabase` (to run one `db.transaction`) | UI, `app/`, Drift tables, DAOs, Drift, platform and I/O plugins                                                                   | `use_cases_forbid_ui`                   |
| Repositories (`data/repositories/*.dart`)                                                 | Services, `AppDatabase`, DAOs, domain models                                       | UI, use cases, `app/`                                                                                                             | `repositories_forbid_upstream`          |
| Services (`data/services/*.dart`)                                                         | External SDKs only (Drift, Dio, flutter_secure_storage, …)                         | Repositories, `data/database/`, domain models, use cases, UI, `app/`                                                              | `services_forbid_upstream_and_siblings` |
| Domain models (`domain/models/*.dart`)                                                    | Pure packages (Freezed, `json_annotation`, …), other domain models                 | `data/`, use cases, UI, `app/`, Drift                                                                                             | `models_forbid_non_pure`                |
| Database (`data/database/*.dart`)                                                         | Drift, its own tables and DAOs                                                     | Services, repositories, `domain/`, UI, `app/`                                                                                     | `database_forbid_upstream`              |
| Core (`core/*`)                                                                           | Flutter SDK and pure packages (`intl`, …), domain models (`domain/models/`)        | `data/`, use cases, any `ui/` file including the theme, `app/`                                                                    | `core_stays_pure`                       |
| Theme (`ui/core/theme/`)                                                                  | Flutter SDK, `core/`, domain models, the rest of the theme                         | `data/`, use cases, the rest of `ui/`, `app/`                                                                                     | `theme_stays_pure`                      |
| App (`app/*`, except `app/providers/service_providers.dart`)                              | Any layer, to wire it up                                                           | `package_info_plus`, `path_provider`, `file_picker`, `file_selector`, `google_sign_in`                                            | `app_forbids_platform_plugins`          |

These rules are enforced by `test/unit/architecture/layer_boundaries_test.dart` (rules and the pre-existing-violation baseline live in `import_analysis_options.yaml`; run as `flutter test test/unit/architecture/`) and by the `riverpod_lint` analysis-server plugin configured under `plugins:` in `analysis_options.yaml`. The test also fails when a `lib/` file matches no rule (only `main.dart`, `app/providers/service_providers.dart` and the generated `l10n/` are exempt), a `lib/ui/` file matches more than one, or a rule matches no file.

"Repositories" and "services" include the providers that build them. Under `ui/`, only controllers and `*_providers.dart` in `view_models/` may import `app/providers/repository_providers.dart`, and no file may import `app/providers/service_providers.dart` or `app/providers/app_database_provider.dart`. External SDKs belong in services, so no `ui/` file may import a platform or I/O plugin such as `package_info_plus`, `dio`, `file_picker`, `file_selector`, `path_provider`, `url_launcher` (which `core/utils/system_browser.dart` wraps) or `google_sign_in`. No `ui/` file may export `app/providers/repository_providers.dart`, `app/providers/service_providers.dart` or anything under `data/repositories/`, `data/services/` or `data/database/`, so a controller cannot pass them on to widgets. In `app/`, only `app/providers/service_providers.dart` may import `package_info_plus`, `path_provider`, `file_picker`, `file_selector` or `google_sign_in`.

### SSOT Rule

Only repositories write to the database or to external stores. Controllers and use cases invoke repository methods; they never construct `Insertable` rows, call `.insert()` on DAOs, or write to `flutter_secure_storage` directly.

### Controller Contract

Every controller exposes two surfaces:

- **State** — an immutable Freezed sealed union (e.g., `HomeState.loading | .empty | .data(...) | .error`)
- **Commands** — typed methods for user actions (`saveTransaction(...)`, `deleteTransaction(id)`). A command that can fail in a way the user must see returns a Freezed sealed **outcome** instead of throwing (e.g., `ArchiveCategoryOutcome.ok | .hasActiveRecurringRule | .failed`); see [Error Handling Pattern](#error-handling-pattern).

Widgets read state and invoke commands. Widgets never mutate state directly and never perform data-layer work (grouping, formatting, aggregation) in `build()`.

### Controller Responsibilities

Controllers transform domain models into presentation-friendly state. For example, `HomeController` consumes `Stream<List<Transaction>>` from `TransactionRepository` and emits `HomeState.data(daysGroupedByDate, summariesByCurrency, pendingBadgeCount)` — the widget renders this without any further transformation.

### Domain Models vs Drift Data Classes

Drift generates data classes from each table definition; these stay **inside repositories only**. Repositories map Drift rows into Freezed domain models in `domain/models/` and return those to controllers. This isolates the UI and domain layers from schema changes.

### Reactive Data Flow

Repositories expose `Stream<T>` for list queries (backed by Drift's `.watch()`). Controllers use `StreamNotifier` / `AsyncNotifier` from Riverpod so the UI reactively updates on insert/delete/edit without manual refresh.

### Folder Structure

```text
lib/
  main.dart                  # a single `await bootstrap()`
  app/
    app.dart                 # MaterialApp, root ProviderScope
    router.dart              # go_router configuration
    bootstrap.dart           # Async init sequence, provider overrides
    providers/
      app_database_provider.dart
      repository_providers.dart     # repositories + use cases; in ui/, controllers and *_providers.dart only
      service_providers.dart        # services (Dio, CSV files, package info, Google auth); app/providers/ only
      exchange_rates_provider.dart
      app_version_provider.dart
      theme_provider.dart
      locale_provider.dart
      default_currency_provider.dart
      splash_redirect_provider.dart
      app_update_provider.dart
      app_restart_provider.dart     # in-process restart that finishes a restore
  core/
    constants.dart
    l10n/
      app_localizations_delegates.dart  # MaterialApp localizationsDelegates (material_ui)
    utils/
      money_formatter.dart
      icon_registry.dart
      color_palette.dart
      date_helpers.dart              # Day math; locale date formats (cached formatDisplayDate, formatDisplayDateTime)
      decimal_rounding.dart          # Decimal string ↔ minor units (CSV import/export)
      csv_import_parser.dart         # Pure CSV import parser (Fortune City and Ledgerly exports)
      transactions_csv.dart          # Pure transactions CSV encoder (export)
      box_shadow.dart
      csv_import_keys.dart           # Matching keys shared by CSV import preview and commit
      currency_converter.dart
      system_browser.dart            # url_launcher wrapper
  data/
    database/
      app_database.dart      # Drift database, schemaVersion, migrations
      tables/
        transactions_table.dart
        categories_table.dart
        account_types_table.dart
        accounts_table.dart
        currencies_table.dart
        user_preferences_table.dart
        shopping_list_items_table.dart
        recurring_rules_table.dart
        pending_transactions_table.dart
        exchange_rates_table.dart
      daos/
        transaction_dao.dart
        category_dao.dart
        account_type_dao.dart
        account_dao.dart
        currency_dao.dart
        user_preferences_dao.dart
        shopping_list_dao.dart
        recurring_rule_dao.dart
        pending_transaction_dao.dart
        exchange_rate_dao.dart
    services/
      locale_service.dart
      exchange_rate_service.dart    # Dio-based HTTP client for FX rates
      app_release_service.dart      # Dio: latest GitHub release lookup + APK download; path_provider: <cache>/updates/
      apk_installer_service.dart    # Platform channel to Android's PackageInstaller
      csv_file_service.dart         # file_selector picker + file_picker save dialog; deletes platform temp copies
      package_info_service.dart     # package_info_plus: installed version + build number
      database_file_service.dart    # path_provider: database path, backup snapshot, staged restore
      google_auth_service.dart      # google_sign_in: drive.appdata grant and access tokens
      google_drive_service.dart     # Dio: Drive v3 REST on the appDataFolder
    repositories/
      transaction_repository.dart
      category_repository.dart
      account_type_repository.dart
      account_repository.dart
      currency_repository.dart
      user_preferences_repository.dart
      shopping_list_repository.dart
      recurring_rules_repository.dart
      pending_transaction_repository.dart
      exchange_rate_repository.dart
      app_update_repository.dart
      backup_repository.dart
      repository_exceptions.dart
    seed/                                  # First-run seed orchestration
      first_run_seed.dart
  domain/
    models/                                # Freezed domain models
      transaction.dart
      category.dart
      account_type.dart
      account.dart
      currency.dart
      shopping_list_item.dart
      recurring_rule.dart
      recurring_rule_draft.dart
      pending_transaction.dart
      category_slice.dart
      account_slice.dart
      currency_slice.dart
      time_bucket_slice.dart
      app_update.dart
      csv_import.dart                      # CSV import rows, errors, plan and result
      drive_backup.dart                    # Backup frequency, failures and Drive backup records
    use_cases/                             # Work that coordinates several repositories
      recurring_generation_use_case.dart   # Cold-start recurring rule engine
      csv_import_use_case.dart             # CSV load, dedup and atomic commit (Fortune City or Ledgerly)
      csv_export_use_case.dart             # Date-range CSV export through the save dialog
  ui/
    core/
      theme/
        app_theme.dart
        color_schemes.dart
        analysis_colors.dart
      widgets/
        adaptive_shell.dart  # 600dp nav switch (NavigationBar ↔ NavigationRail)
        adaptive_sheet.dart  # 600dp picker switch (bottom sheet ↔ constrained Dialog)
        confirm_dialog.dart  # Cancel / confirm AlertDialog resolving to bool
        undo_snack_bar.dart  # clear-then-show Undo snackbar for the kUndoWindow
        redirect_to_center.dart  # sends a press on a child's margin to its tap target
    features/
      splash/
        view_models/
          splash_controller.dart
          splash_state.dart
        views/
          splash_screen.dart
          splash_sun_background.dart
          splash_day_count.dart
          splash_rainbow_gradient_text.dart
          splash_enter_button.dart
      home/
        view_models/
          home_controller.dart
          home_state.dart
          home_providers.dart
          pending_controller.dart
          pending_state.dart
        views/
          home_screen.dart
          summary_strip.dart
          day_navigation_header.dart
          transaction_tile.dart
          pending_section.dart
          pending_snack_bars.dart
          pending_transactions_screen.dart
          pending_badge.dart
      transactions/
        view_models/
          transaction_form_controller.dart
          transaction_form_state.dart
          transactions_providers.dart
          keypad_state.dart
          amount_formula.dart
        views/
          transaction_form_screen.dart
          calculator_keypad.dart
          category_chip.dart
          account_selector_tile.dart
          account_picker_sheet.dart
          currency_selector_tile.dart
          currency_picker_sheet.dart
          date_field.dart
          memo_field.dart
          memo_suggestions.dart
          memo_picker_sheet.dart
          amount_display.dart
          transaction_type_segmented_control.dart
      categories/
        view_models/
          categories_controller.dart
          categories_state.dart
        views/
          categories_screen.dart
          category_tile.dart
          category_display.dart
          category_form_sheet.dart
          category_picker.dart
          category_icon_picker.dart
          category_color_picker.dart
      analysis/
        views/
          analysis_screen.dart
          analysis_search_field.dart
        charts/
          view_models/
            charts_controller.dart
            charts_state.dart
            charts_providers.dart
            charts_net_total_providers.dart
            charts_range_providers.dart
            charts_selection_controller.dart
            account_filter_providers.dart
            selected_slice.dart
            slice_drilldown_controller.dart
            slice_drilldown_data.dart
            trend_series.dart
          views/
            charts_section.dart
            period_selector.dart
            period_picker_sheet.dart
            charts_summary_card.dart
            charts_breakdown_card.dart
            dimension_toggle.dart
            category_pie_chart.dart
            chart_legend.dart
            charts_trend_card.dart
            daily_bar_chart.dart
            selected_slice_items_list.dart
            slice_transaction_row.dart
            account_filter_button.dart
            account_filter_sheet.dart
        search/
          view_models/
            analysis_controller.dart
            analysis_state.dart
            analysis_providers.dart
            category_search_detail_controller.dart
            category_search_detail_state.dart
          views/
            category_search_detail_screen.dart
            category_search_tile.dart
            transaction_search_row.dart
      accounts/
        view_models/
          accounts_controller.dart
          accounts_state.dart
          accounts_providers.dart
        views/
          account_form_screen.dart
          manage_accounts_body.dart
          account_tile.dart
          account_type_display.dart
          currency_display.dart
          amount_minor_units_field.dart
          account_type_picker_sheet.dart
          currency_picker_sheet.dart
      shopping_list/
        view_models/
          shopping_list_controller.dart
          shopping_list_state.dart
          shopping_list_providers.dart
        views/
          shopping_list_screen.dart
          shopping_list_item_labels.dart
      recurring/
        view_models/
          recurring_rules_controller.dart
          recurring_rules_state.dart
          recurring_rule_form_controller.dart
          recurring_rule_form_state.dart
        views/
          recurring_rules_screen.dart
          recurring_rule_form_screen.dart
      settings/
        view_models/
          settings_controller.dart
          settings_state.dart
          app_update_controller.dart
          app_update_state.dart
        views/
          settings_screen.dart
          about_screen.dart
          manage_accounts_sheet.dart   # adaptive sheet/dialog for account management
          manage_accounts_tile.dart    # Settings list tile that opens the sheet
          splash_settings_section.dart
          settings_section.dart
          theme_mode_selector.dart
          language_selector.dart
          default_currency_tile.dart
          new_version_badge.dart
        csv_export/
          view_models/
            csv_export_controller.dart
            csv_export_state.dart
          views/
            csv_export_screen.dart
        csv_import/
          view_models/
            csv_import_controller.dart
            csv_import_state.dart
            csv_import_matcher.dart  # account/category matching against l10n labels
          views/
            csv_import_screen.dart
            csv_import_preview_sections.dart
            csv_account_resolution_sheet.dart
        backup/
          view_models/
            backup_controller.dart
            backup_state.dart
            backup_providers.dart
          views/
            backup_screen.dart
test/
  unit/
    services/
    repositories/
    use_cases/
    controllers/
    utils/
  widget/
    features/
      analysis/
      home/
      transactions/
      recurring/
      accounts/
      categories/
      settings/
      shopping_list/
      splash/
  integration/
  support/    # shared in-memory DB + ProviderContainer fixtures
l10n/
  app_en.arb
  app_zh.arb            # Base Chinese fallback (required by flutter_localizations)
  app_zh_TW.arb
  app_zh_CN.arb
```

### Bootstrap Sequence

`app/bootstrap.dart` defines the ordered async init before `runApp`:

1. `WidgetsFlutterBinding.ensureInitialized()`
2. Open `AppDatabase` (async) — first, if a cloud backup restore staged `ledgerly.sqlite.restore`, it swaps it in as the database file and keeps the old one as `ledgerly.sqlite.old` (see [Cloud Backup → Restore](#restore)); then runs migrations if `schemaVersion` changed. If this or a later step before `runApp` fails while `ledgerly.sqlite.old` exists, bootstrap puts the old file back and starts again on it
3. Initialize `LocaleService`, resolve device locale for default-currency fallback
4. Initialize locale data for the active locale and the three MVP locales (`en_US`, `zh_TW`, `zh_CN`) so `intl` date formatting is ready before first render
5. Read `user_preferences` table
6. First-run seed (if empty DB): seed `currencies`, default categories, default account types (Cash, Investment), one `Cash` account (of type `accountType.cash`), `default_currency` from device locale
7. Configure `ProviderScope` with overrides injecting the opened `AppDatabase` into `appDatabaseProvider`
8. `runApp(ProviderScope(overrides: [...], child: App()))`

### Technology Stack

| Concern           | Technology                                                     |
|-------------------|----------------------------------------------------------------|
| App shell / state | Riverpod + `riverpod_generator`                                |
| Local database    | Drift + drift_flutter (per-entity DAOs)                        |
| Navigation        | go_router (`StatefulShellRoute`)                               |
| Domain models     | Freezed + json_annotation                                      |
| i18n              | flutter_localizations + intl                                   |
| Code generation   | build_runner, drift_dev, riverpod_generator                    |
| UI components     | flutter_slidable                                               |
| Charts            | fl_chart                                                       |
| HTTP client       | Dio (exchange-rate fetching, app updates, Google Drive backup) |
| Native splash     | flutter_native_splash                                          |
| Testing           | mocktail, Drift in-memory DB                                   |

---

## Database Schema

### Money Storage Policy

All monetary amounts are stored as **integer minor units** — the smallest indivisible unit of the currency: cents for USD (`2` decimals), yen for JPY (`0` decimals), wei for ETH (`18` decimals), and so on. Floating-point types are never used for money. This eliminates rounding drift across sums, monthly summaries, and long-lived balances.

> **Open limit: 18-decimal tokens ([#146](https://github.com/BigtoC/ledgerly/issues/146)).** Minor units are a signed 64-bit `int` in Dart and an `INTEGER` in SQLite, whose largest value is 9,223,372,036,854,775,807. At 18 decimals that is about 9.22 tokens, and the limit applies to every stored amount and every `SUM`. A 10 DAI transfer can't be stored, and two 5 ETH transactions can't be totalled, because SQLite's `SUM` raises `integer overflow`. The calculator keypad doesn't stop at the limit either: typing digits (`KeypadState.push`) and `+`/`−` wrap past it into wrong numbers, while `×`/`÷` clamp. With fiat it takes 17 integer digits in a 2-decimal currency, or 19 in JPY, so it can be reached but no real amount does. Nothing in the app uses 18 decimals yet. **Resolve this before any crypto feature (wallet sync, token seeding) ships.** The options:
>
> - **Block at the limit:** a keypad press that would take an operand, running total or result outside `int` range is a no-op. Needed whichever storage is chosen, but on its own it doesn't let wallet sync store real transfers.
> - **Cap the ledger precision of tokens:** `currencies.decimals` keeps fewer places than the chain (for example 8), and wallet sync rounds each transfer once with `decimalStringToMinorUnits(scale:)`. No schema change, and nothing below 10⁻⁸ of a token is lost, but balances can differ from the chain by that dust.
> - **Wider storage:** keep token amounts as `BigInt` or a decimal string end to end. SQLite has no 128-bit integer, so amounts become `TEXT` and every `SUM`, sort and chart total moves into Dart.

Formatting to a decimal string happens only at the UI boundary via `core/utils/money_formatter.dart`, which divides by `10^currencies.decimals` and applies locale-aware grouping via `intl`'s `NumberFormat.currency`.

### MVP Currency Policy

MVP supports multi-currency accounts and transactions. `user_preferences.default_currency` is configurable and used as the default for new accounts, the first seeded account, and preferred display currency in Settings. MVP stores original amounts in the transaction's native currency without auto-conversion; mixed-currency summaries are grouped by currency. Phase 2 fetches currency prices and auto-converts balances, summaries, and charts into the user's default currency while preserving original amounts.

### currencies

| Column        | Type    | Constraints                                          |
|---------------|---------|------------------------------------------------------|
| code          | TEXT    | PRIMARY KEY — ISO 4217 for fiat, symbol for tokens   |
| decimals      | INTEGER | NOT NULL — 2 for USD, 0 for JPY, 18 for ETH/ERC-20   |
| symbol        | TEXT    | display symbol (`$`, `¥`, `NT$`, …)                  |
| name_l10n_key | TEXT    | localized currency name key (`currency.usd`, …)      |
| custom_name   | TEXT    | nullable user override — see Notes                   |
| is_token      | BOOL    | DEFAULT false — flags Phase 2 crypto tokens          |
| sort_order    | INTEGER |                                                      |

Notes:
- Seeded at first launch with common fiat codes (USD, EUR, JPY, TWD, CNY, HKD, GBP, CAD, SGD, AUD, NZD). Phase 2 seeds token entries (ETH, USDC, USDT, …).
- Every seeded currency carries `name_l10n_key = 'currency.<code>'` (e.g. `currency.usd`, `currency.twd`) so the display name can be localized at render time. Users may override the display name by writing `custom_name` — locale changes leave `name_l10n_key` untouched so renames do not duplicate or orphan rows. Same pattern as `categories` / `account_types`.
- `transactions.currency`, `accounts.currency`, and `pending_transactions.currency` are foreign keys to `currencies.code`.
- Single source of truth for how many minor units a currency has. Never duplicate `decimals` onto transaction rows.

### transactions

| Column             | Type     | Constraints                                             |
|--------------------|----------|---------------------------------------------------------|
| id                 | INTEGER  | PRIMARY KEY AUTO                                        |
| uuid               | TEXT     | NOT NULL UNIQUE — random v4 UUID set on insert (v8)     |
| amount_minor_units | INTEGER  | NOT NULL — see Money Storage Policy                     |
| currency           | TEXT     | NOT NULL REFERENCES currencies(code)                    |
| category_id        | INTEGER  | NOT NULL REFERENCES categories                          |
| account_id         | INTEGER  | NOT NULL REFERENCES accounts                            |
| memo               | TEXT     |                                                         |
| amount_formula     | TEXT     | nullable — keypad expression behind the amount (v6)     |
| date               | DATETIME | NOT NULL                                                |
| created_at         | DATETIME | NOT NULL — set by repository on insert                  |
| updated_at         | DATETIME | NOT NULL — set by repository on insert and every update |

Notes:
- Transaction type (expense/income) is derived from the linked category's `type` field. A category's `type` becomes immutable after the first transaction uses it, so historical transaction meaning cannot be changed later by editing the category.
- **No third `type` value exists or will be added.** Phase 2 account transfers and wallet sync model direction as expense/income from the tracked account's (or wallet address's) perspective: inflow **into** the tracked account = **income**; outflow **out of** the tracked account = **expense**. An account-to-account transfer produces two transactions (expense on the source, income on the destination) linked by shared memo / timestamp — not a single `'transfer'` type.
- `memo` is optional free-form user text and must support Unicode across all supported locales.
- `amount_formula` records the calculator expression that produced `amount_minor_units`, such as `3.5+10.5+11+3`. It is canonical ASCII that does not depend on locale: operands as typed with `.` as the decimal separator and trailing fractional zeros dropped, operators `+ - * /`, a percent operand followed by `%`, no spaces. It is evaluated strictly left to right. A percent operand depends on the operator before it, as on phone calculators: after + or − it is that percent of the running total (`200-10%` is 180), after × or ÷ it is a hundredth (`200*10%` is 20, `200/10%` is 2000), and with no operator before it, a hundredth on its own (`10%` is 0.1). Percent arithmetic rounds half away from zero in minor units, like × and ÷. Wherever × or ÷ follows + or −, the expression so far is bracketed, so the keys `1 + 2 × 2` are stored as `(1+2)*2` and shown as `(1 + 2) × 2 = 6`, which reads the same under usual precedence. Only this canonical form is accepted when reading. Subtotals may go negative; only the finished amount is clamped to zero. It is null when the amount was typed without an operator or `%`. A build from before `%` cannot parse a percent formula, so it ignores it and keeps the stored amount. When the form opens a transaction, it parses the formula and recalculates the result on the keypad, so the user can see and edit the calculation. `amount_minor_units` stays authoritative: a formula that does not parse, or that recalculates to a different amount, is ignored.
- `currency` stores the original transaction currency. Phase 2 conversion never overwrites the original `amount_minor_units` or `currency`.
- `uuid` identifies the transaction on every device; `id` is unique only inside one install. A Drift client default sets it on every insert path (form, recurring approval, shopping-list conversion, import), and `save` never writes it, so an edit keeps it. Only `insertImported` writes a uuid it is given: a Ledgerly export's. The CSV export writes it in the `id` column. Integer primary and foreign keys stay as they are, and no other table has a uuid.
- `created_at` and `updated_at` are populated by `TransactionRepository`, not by the database. On insert, both are set to `DateTime.now()`. On every update, `updated_at` is refreshed to `DateTime.now()` and `created_at` is left unchanged.
- **Exception: CSV import.** `TransactionRepository.insertImported` keeps each row's `created_at` as the source file's Recorded At (Ledgerly export: its `created_at`), so imported history keeps its original times and re-imports can be detected. `updated_at` is the import time, read once and shared by every row in the call. Later edits preserve the imported `created_at` like any other.

### categories

| Column      | Type    | Constraints                            |
|-------------|---------|----------------------------------------|
| id          | INTEGER | PRIMARY KEY AUTO                       |
| l10n_key    | TEXT    | UNIQUE, nullable for custom categories |
| custom_name | TEXT    | nullable user override                 |
| icon        | TEXT    | NOT NULL — icon-registry string key    |
| color       | INTEGER | NOT NULL — index into `color_palette`  |
| type        | TEXT    | NOT NULL — 'expense' or 'income'       |
| sort_order  | INTEGER |                                        |
| is_archived | BOOL    | DEFAULT false                          |

Notes:
- Seeded categories use `l10n_key` for stable identity and localized display.
- Renaming a seeded category writes `custom_name` but keeps `l10n_key`, so locale changes do not duplicate or orphan categories.
- Categories with existing transactions can be archived but not hard-deleted.
- Unused custom categories may be deleted.
- `icon` is a string key resolved at render time via `core/utils/icon_registry.dart`; unknown keys fall back to a default icon.
- `color` is a fixed index into `core/utils/color_palette.dart`; indices are append-only across app versions.

### account_types

| Column           | Type    | Constraints                                      |
|------------------|---------|--------------------------------------------------|
| id               | INTEGER | PRIMARY KEY AUTO                                 |
| l10n_key         | TEXT    | UNIQUE, nullable for custom account types        |
| custom_name      | TEXT    | nullable user override                           |
| default_currency | TEXT    | nullable REFERENCES currencies(code)             |
| icon             | TEXT    | NOT NULL — icon-registry string key              |
| color            | INTEGER | NOT NULL — index into `color_palette`            |
| sort_order       | INTEGER |                                                  |
| is_archived      | BOOL    | DEFAULT false                                    |

Notes:
- Seeded account types use `l10n_key` for stable identity and localized display; custom account types set `custom_name` and leave `l10n_key` NULL.
- Renaming a seeded account type writes `custom_name` but keeps `l10n_key`, so locale changes do not duplicate or orphan types. Same pattern as `categories`.
- `default_currency` is used to pre-fill the currency when the user creates a new account of this type; falls back to `user_preferences.default_currency` when NULL. Users can still change the currency on any individual account.
- Account types with existing accounts can be archived but not hard-deleted. Unused custom account types may be deleted.
- `icon` and `color` follow the same indirection rules as `categories` — string key resolved via `icon_registry.dart`, integer index into the append-only `color_palette.dart`. Never raw `IconData` or ARGB.

### accounts

| Column                      | Type    | Constraints                           |
|-----------------------------|---------|---------------------------------------|
| id                          | INTEGER | PRIMARY KEY AUTO                      |
| name                        | TEXT    | NOT NULL                              |
| account_type_id             | INTEGER | NOT NULL REFERENCES account_types(id) |
| currency                    | TEXT    | NOT NULL REFERENCES currencies(code)  |
| opening_balance_minor_units | INTEGER | DEFAULT 0 — see Money Storage Policy  |
| icon                        | TEXT    |                                       |
| color                       | INTEGER |                                       |
| sort_order                  | INTEGER |                                       |
| is_archived                 | BOOL    | DEFAULT false                         |

Notes:
- New accounts default currency from `account_types.default_currency`; if NULL, fall back to `user_preferences.default_currency`. User can override on creation.
- `account_type_id` is required; archiving an account type does not cascade-archive accounts, but new-account creation hides archived types from the picker.
- Tracked balance is derived in the account's native currency from transactions assigned to that account.
- MVP Home and Analysis surfaces group totals by original currency. Phase 2 can also show auto-converted totals in `default_currency`.
- Accounts with existing transactions can be archived but not hard-deleted.
- Transfers, reconciliation, and credit-card payoff flows are deferred to Phase 2.

### exchange_rates (Phase 2 — shipped 2026-05-17)

| Column         | Type     | Constraints                               |
|----------------|----------|-------------------------------------------|
| id             | INTEGER  | PRIMARY KEY AUTO                          |
| base_currency  | TEXT     | NOT NULL REFERENCES currencies(code)      |
| quote_currency | TEXT     | NOT NULL REFERENCES currencies(code)      |
| rate_scaled_e9 | INTEGER  | NOT NULL — `round(rate × 10⁹)`, CHECK > 0 |
| fetched_at     | DATETIME | NOT NULL                                  |

Indexes:
- `idx_exchange_rates_pair (base_currency, quote_currency)` UNIQUE — one row per currency pair.

Notes:
- Rate is stored as `rate_scaled_e9` = `round(rate × 10⁹)`, which fits any fiat rate comfortably in int64 (max representable rate ≈9.2×10⁹). A fixed scale is used rather than a numerator/denominator fraction because the API returns rates as `double` — the fraction representation would not preserve information already lost at parse time.
- Stores forward rates only (foreign → default currency); no inverse rows. UI always looks up the foreign→default direction.
- Original transaction and account amounts remain unchanged; conversion is additive display data.
- See `lib/data/services/exchange_rate_service.dart` for the HTTP client and `lib/data/repositories/exchange_rate_repository.dart` for persistence/refresh orchestration.

### pending_transactions (Phase 2)

| Column             | Type     | Constraints                                                                         |
|--------------------|----------|-------------------------------------------------------------------------------------|
| id                 | INTEGER  | PRIMARY KEY AUTO                                                                    |
| source             | TEXT     | NOT NULL — 'blockchain', 'recurring'                                                |
| amount_minor_units | INTEGER  | NOT NULL — see Money Storage Policy                                                 |
| currency           | TEXT     | NOT NULL REFERENCES currencies(code)                                                |
| category_id        | INTEGER  | REFERENCES categories, nullable                                                     |
| account_id         | INTEGER  | NOT NULL REFERENCES accounts                                                        |
| memo               | TEXT     | nullable                                                                            |
| date               | DATETIME | NOT NULL                                                                            |
| fetched_at         | DATETIME | NOT NULL                                                                            |
| token_name         | TEXT     | nullable, blockchain-specific                                                       |
| token_symbol       | TEXT     | nullable, blockchain-specific                                                       |
| token_decimals     | INTEGER  | nullable, blockchain-specific (used before the token is registered in `currencies`) |
| contract_address   | TEXT     | nullable, blockchain-specific                                                       |
| from_address       | TEXT     | nullable, blockchain-specific                                                       |
| to_address         | TEXT     | nullable, blockchain-specific                                                       |
| tx_hash            | TEXT     | UNIQUE, nullable, blockchain-specific                                               |
| blockchain         | TEXT     | nullable, blockchain-specific                                                       |
| recurring_rule_id  | INTEGER  | REFERENCES recurring_rules, nullable                                                |

Notes:
- Universal staging table for auto-generated transactions from any source.
- Shared fields (`amount_minor_units`, `currency`, `category_id`, `account_id`, `memo`, `date`) are common to all sources.
- Blockchain fields populated only when `source = 'blockchain'`; `currency` usually comes from the token symbol / reviewed asset code, and `category_id` is nullable since user assigns it during review. If the token isn't yet in `currencies`, `token_decimals` carries the scaling factor until the token is registered.
- Recurring fields populated when `source = 'recurring'`; `category_id` and `currency` are pre-filled from the recurring rule.
- `tx_hash` UNIQUE constraint prevents blockchain duplicates.
- Approve: validate required fields, insert into `transactions` with original `currency` and `amount_minor_units`, delete from `pending_transactions`.
- Reject: delete from `pending_transactions`.

### recurring_rules (Phase 2 — shipped 2026-05-08)

| Column             | Type     | Constraints                                                            |
|--------------------|----------|------------------------------------------------------------------------|
| id                 | INTEGER  | PRIMARY KEY AUTO                                                       |
| name               | TEXT     | NOT NULL — mirrored from `memo` on save (see *Rule label*, below)      |
| amount_minor_units | INTEGER  | NOT NULL — fixed amount per occurrence; see Money Storage Policy       |
| currency           | TEXT     | NOT NULL REFERENCES currencies(code)                                   |
| category_id        | INTEGER  | NOT NULL REFERENCES categories                                         |
| account_id         | INTEGER  | NOT NULL REFERENCES accounts                                           |
| memo               | TEXT     | nullable — user-visible rule label, copied into generated pending rows |
| frequency          | TEXT     | NOT NULL — `'daily' \| 'weekly' \| 'monthly' \| 'yearly'`              |
| day_of_week        | INTEGER  | nullable — 0=Sun..6=Sat; required when `frequency='weekly'`            |
| day_of_month       | INTEGER  | nullable — 1-31; required when `frequency='monthly'` or `'yearly'`     |
| month_of_year      | INTEGER  | nullable — 1-12; required when `frequency='yearly'`                    |
| is_active          | BOOL     | DEFAULT true — `false` = paused                                        |
| is_archived        | BOOL     | DEFAULT false — `true` = soft-deleted                                  |
| next_due_date      | DATETIME | NOT NULL — denormalized for fast "which rules are due?" queries        |
| last_error         | TEXT     | nullable — most recent generation failure                              |
| last_error_at      | DATETIME | nullable — when `last_error` was recorded                              |
| created_at         | DATETIME | NOT NULL                                                               |
| updated_at         | DATETIME | NOT NULL                                                               |

Indexes:
- `idx_recurring_active_due (is_active, next_due_date)` — drives the cold-start "which rules are due?" lookup.
- `idx_recurring_archived (is_archived)` — filters the management list.
- Partial UNIQUE index `idx_pending_recurring_unique_partial ON pending_transactions(recurring_rule_id, date) WHERE source = 'recurring' AND recurring_rule_id IS NOT NULL` — DB-level idempotency backstop for the catch-up loop.

Notes:
- **Rule label.** `recurring_rules.memo` is the user-visible label ("Netflix", "Rent"). The form has no separate Name field — the user types into one input that drives both columns. On save the repository copies the trimmed memo verbatim into `name` (NOT NULL legacy column) and `memo`. List tiles read `memo ?? name` for forward compatibility.
- **Initial `next_due_date`** computed from `frequency` + creation date, with month-end clamping (Feb 5 + `day_of_month=31` → Feb 28) and leap-year clamping (Feb 29 on a non-leap year → Feb 28).
- **Day-of-month anchor.** Subsequent advances always anchor on `day_of_month`, not on the previously fired date. After clamping `day_of_month=31` to Feb 28, the next advance returns to Mar 31, not Mar 28.
- **Pause/resume.** Pausing flips `is_active=false`. Resuming recomputes `next_due_date` from today using the same formula as initial calculation. Periods missed while paused are **not** back-generated.
- **Archive-instead-of-delete.** Soft-delete sets `is_archived=true` and `is_active=false`; existing pending items survive. No hard-delete UI.
- **Generation cap.** `RecurringGenerationUseCase` generates at most 12 occurrences per rule per pass; rules >12 periods stale fast-forward to the most recent occurrence and surface a cap-hit signal in the result.
- **Edit propagation.** Edits to a rule affect future generations only. Already-generated pending rows are untouched; the form surfaces a non-blocking notice when `pending_transactions.countByRecurringRule(id) > 0`.

### Recurring Rule Form composition

The create/edit form lives at `/settings/recurring/new` and `/settings/recurring/:id` and reuses transaction-form widgets for visual parity:
- **Name** input → backed by `state.memo`; the only free-text field.
- **Amount** display + `CalculatorKeypad` — same widget as the transaction form. Decimals come from the selected account's currency. Operators (`+ − × ÷`) and `%` are supported; AC and long-press ⌫ clear. The keypad's `=` finishes the calculation, and its Save key saves the rule like the AppBar action.
- **Category** picker → `CategoryChip` opens `showCategoryPicker(type: expense)`; v1 supports expense rules only.
- **Account** picker → `AccountSelectorTile` opens `showAccountPickerSheet`.
- **Frequency** dropdown with conditional sub-fields (weekday chips for weekly, day-of-month stepper for monthly, month dropdown + day-of-month stepper for yearly).
- **Delete** outlined button (edit mode only) → confirmation dialog → archive.

### wallet_addresses (Phase 2)

| Column               | Type     | Constraints                       |
|----------------------|----------|-----------------------------------|
| id                   | INTEGER  | PRIMARY KEY AUTO                  |
| address              | TEXT     | NOT NULL                          |
| label                | TEXT     | nullable (user-friendly name)     |
| account_id           | INTEGER  | NOT NULL REFERENCES accounts      |
| last_sync_timestamp  | INTEGER  | nullable (UNIX timestamp)         |
| created_at           | DATETIME | NOT NULL                          |

Notes:
- Each wallet is mapped to a specific Ledgerly account.
- `last_sync_timestamp` used as `fromTimestamp` in Ankr API calls to only fetch new transfers since last sync.

### user_preferences

| Column | Type | Constraints  |
|--------|------|--------------|
| key    | TEXT | PRIMARY KEY  |
| value  | TEXT | JSON-encoded |

Stores theme preference (light/dark), default account, default currency, locale, first-run state, and splash screen settings.

**Splash screen keys:**
- `splash_enabled` — bool, default true
- `splash_start_date` — ISO date string, nullable
- `splash_display_text` — string, default uses l10n template
- `splash_button_label` — string, default uses l10n "Enter"

**Cloud backup keys (Phase 3; see [Cloud Backup](#cloud-backup-phase-3--shipped-2026-11-25)):**
- `backup_frequency` — `off` | `daily` | `weekly`, default `off`
- `last_backup_at` — ISO 8601 UTC time of this device's last successful backup or restore, nullable
- `pending_backup_at` — ISO 8601 UTC `created_at` of an upload whose response has not arrived, nullable; null once a backup succeeds. A backup that finds a Drive file with this device's id at that time takes it as this device's own (it becomes `last_backup_at`), not a clone's
- `device_id` — random id that tags this device's backup in Drive; kept through a restore of this device's own backup (a restore of another device's backup, and a device without one, gets a new one), and replaced before a backup that finds a newer Drive file with the same id
- `backup_account_email` — email of the Google account connected on this device, nullable; null means not connected

### shopping_list_items

| Column                      | Type     | Constraints                                  |
|-----------------------------|----------|----------------------------------------------|
| id                          | INTEGER  | PRIMARY KEY AUTO                             |
| category_id                 | INTEGER  | NOT NULL REFERENCES categories(id)           |
| account_id                  | INTEGER  | NOT NULL REFERENCES accounts(id)             |
| memo                        | TEXT     | nullable                                     |
| draft_amount_minor_units    | INTEGER  | nullable — see Notes                         |
| draft_currency_code         | TEXT     | nullable REFERENCES currencies(code)         |
| draft_date                  | DATETIME | NOT NULL                                     |
| created_at                  | DATETIME | NOT NULL                                     |
| updated_at                  | DATETIME | NOT NULL                                     |

Notes:
- Each row represents one future transaction draft. Drafts are expense-only; income-category references are rejected at the repository layer.
- `draft_amount_minor_units` and `draft_currency_code` are an all-or-nothing nullable pair: both null for zero-amount drafts, both non-null for amount-bearing drafts. A non-null currency code must resolve through the `currencies` table.
- Zero-amount drafts intentionally persist no amount/currency pair. When a zero-amount draft is re-opened, the visible currency reseeds from the selected account. When a draft with `amount > 0` is re-opened, the stored `draft_currency_code` is resolved via `CurrencyRepository` and used as-is.
- `draft_date` is required and round-trips the planned transaction date. Re-opening a draft never silently resets the date to today.
- Shopping-list rows participate in hard-delete guards for accounts and categories: an account or category referenced by any draft cannot be hard-deleted (same behaviour as transaction references). Existing `isReferenced` affordances in the UI remain transaction-only; the guard fires only in the repository `delete` methods.
- Shopping-list drafts also participate in category-type locking: a category type cannot be changed from expense to income (or vice versa) if it is referenced by any draft.
- Indexed on `account_id` and `category_id` for the delete-guard count queries.
- Conversion is atomic: `ShoppingListRepository.convertToTransaction(shoppingListItemId, formSnapshot)` opens a single `AppDatabase.transaction`, calls `TransactionRepository.save(tx)`, then deletes the draft row. Either both succeed or neither commits.

### Migration Strategy

- MVP ships with `schemaVersion = 1`. All MVP tables (`currencies`, `transactions`, `categories`, `accounts`, `user_preferences`) exist at v1.
- v2 adds `currencies.custom_name` column.
- v3 adds `shopping_list_items` table.
- v4 adds `recurring_rules` and `pending_transactions` tables, plus the partial UNIQUE index `idx_pending_recurring_unique_partial`.
- v5 adds `exchange_rates` table for multi-currency conversion.
- v6 adds the nullable `transactions.amount_formula` column.
- v7 is data-only (no table changes): it appends the seeded `category.investment` expense row to installs seeded before it existed, and retires `category.personal` (deleted when nothing references it, archived otherwise).
- v8 adds `transactions.uuid` (NOT NULL UNIQUE). SQLite cannot add such a column in place, so the step rebuilds `transactions` with Drift's `alterTable`, giving every existing row a random v4 UUID generated in SQL. Drift turns foreign keys off for the rebuild and back on after it, and re-creates the table's indexes.
- Each schema version has a committed snapshot in `drift_schemas/` (generated via `drift_dev schema dump`).
- Migrations are tested by generating every historical schema and running the upgrade path on both an empty DB and a seeded DB (see Testing Strategy → Repository Tests).
- Breaking schema changes (column type swaps, table splits) require a new version + a documented data-transform step — never rewrite existing migrations in place.

---

## Default Categories

### Color Source — MD3 Baseline

All seeded colors (categories and account types) are picked from the **Material Design 3 baseline palettes** (https://m3.material.io/styles/color/static/baseline). The `core/utils/color_palette.dart` registry stores these as an append-only ordered `List<Color>`; `categories.color` and `account_types.color` are integer indices into that registry. New seeded categories or account types added later must also pick from the MD3 baseline — custom colors invented per-feature break the visual coherence of the app.

### Expense Categories

| Category       | Example memos (informational only)      | Color (MD3 baseline)                                               |
|----------------|-----------------------------------------|--------------------------------------------------------------------|
| Food           | Groceries, Restaurants                  | Red 60 — `#F55E57`                                                 |
| Drinks         | Coffee, Alcohol, Beverages              | Green 40 — `#006C35`                                               |
| Transportation | Gas, Public Transit, Taxi/Ride, Parking | Cyan 70 — `#00BBDF`                                                |
| Shopping       | Clothing, Household                     | Purple 30 — `#5629A4`                                              |
| Housing        | Rent, Utilities, Maintenance            | Green 80 — `#80DA88`                                               |
| Entertainment  | Movies, Games, Subscriptions            | Orange 70 — `#FF8D41`                                              |
| Medical        | Doctor, Pharmacy, Insurance             | Red 50 — `#DB372D`                                                 |
| Education      | Tuition, Books, Courses                 | Purple 30 — `#5629A4`                                              |
| Travel         | Flights, Hotels, Activities             | Cyan 70 — `#00BBDF`                                                |
| 3C             | Phone, Computer, Gadgets                | Blue 30 — `#04409F`                                                |
| Miscellaneous  | —                                       | Neutral Variant 50 — `#79747E`                                     |
| Other          | —                                       | Neutral Variant 50 — `#79747E`                                     |
| Investment     | Funds, Stocks, Crypto, Insurance        | Yellow 80 — `#FCBD00`                                              |

**Color reuse is intentional.** Transportation + Travel share Cyan 70; Shopping + Education share Purple 30; Other + Miscellaneous share Neutral Variant 50. Investment (`category.investment`) deliberately uses the income categories' Yellow 80 and the `trending_up` icon shared with the Investment income category and account type; it was added after launch, so it is seeded last and schema v7 backfills it. Personal (`category.personal`) was retired in the same release and is no longer seeded; its label stays only to name archived rows that still hold history. The `color_palette.dart` registry de-duplicates: each unique color occupies one index, and multiple `categories` rows can reference the same index.

### Income Categories

All seeded income categories share **Yellow 80 — `#FCBD00`**.

| Category     | Example memos (informational only) | Color (MD3 baseline)  |
|--------------|------------------------------------|-----------------------|
| Salary       | —                                  | Yellow 80 — `#FCBD00` |
| Freelance    | —                                  | Yellow 80 — `#FCBD00` |
| Investment   | —                                  | Yellow 80 — `#FCBD00` |
| Gift         | —                                  | Yellow 80 — `#FCBD00` |
| Other Income | —                                  | Yellow 80 — `#FCBD00` |

Income vs expense is also disambiguated by the `+` / `-` amount sign in lists — color is a secondary cue.

Seeded categories use stable `l10n_key` values so locale changes do not create duplicate categories or break references. Users can rename any seeded category, create custom categories, archive seeded categories they do not use, and delete only unused custom categories.

### Default Account Types

| Account Type | `l10n_key`               | Icon key        | Color (MD3 baseline)           | Default Currency                                 |
|--------------|--------------------------|-----------------|--------------------------------|--------------------------------------------------|
| Cash         | `accountType.cash`       | `'wallet'`      | Neutral Variant 70 — `#AEA9B4` | `user_preferences.default_currency` at seed time |
| Investment   | `accountType.investment` | `'trending_up'` | Neutral Variant 70 — `#AEA9B4` | `user_preferences.default_currency` at seed time |

Account type tiles deliberately use a shared neutral tint — account types are visually distinguished by their **icon**, not by color. Users creating custom account types can pick any other palette color if they want color-coded account types. Icon keys (`'wallet'`, `'trending_up'`) resolve via `core/utils/icon_registry.dart` at render time to `Icons.wallet` and `Icons.trending_up` from `package:material_ui`.

Seeded account types follow the same identity rules as seeded categories: `l10n_key` stays stable across renames; user renames write `custom_name` only. Users can add custom account types from Settings > Manage Accounts (name + icon + color + default currency). Archiving / deletion rules match categories: archive when referenced, hard-delete only when unused.

Phase 2 token wallets will be another account type (seeded when the wallet sync milestone lands) — the table shape above is forward-compatible.

---

## Splash Screen (MVP)

### Overview

A standalone day counter feature inspired by [hnotes](https://github.com/BigtoC/hnotes), completely independent from expense tracking. Counts days since a user-configurable meaningful date and displays the count in an hnotes-style visual layout on app launch.

### Two-Stage Launch

1. **Native splash** (`flutter_native_splash`) — static themed screen shown while Flutter engine boots.
2. **Day counter screen** — dynamic Flutter screen shown after initialization, with the interactive day counter.

### Visual Design (hnotes style)

- Sun-themed background image
- Large day count number, prominent center (white, large font ~90)
- Customizable display text rendered as a single line where the resolved
  `{date}` substitution is drawn inline with the rainbow gradient and the
  surrounding text is plain white shadowed text. There is no separate
  standalone date line — the date lives inside the display text so it
  always appears exactly once.
- Default display text: `On {date} start using Ledgerly`. The `{date}`
  token is locale-aware (formatted via `intl.DateFormat.yMMMd`); the
  `{days}` token (whole-day count) is also supported as a plain
  substitution. Users edit the template from Settings → Splash → Display
  text. Empty / whitespace-only overrides fall back to the default. If
  the user's custom template does not contain `{date}`, the splash
  controller auto-prepends `{date} ` so the start date is never hidden.
- Button at bottom to enter the app (default label: localized "Enter", customizable)
- Fade transition to Home on button tap

### Launch Flow

```text
App cold start
  → Native splash (flutter_native_splash) — static, shows during engine init
  → Flutter initializes
  → splash_enabled?
    → yes + date set → Day Counter screen → tap → Home
    → yes + no date → Date Picker → save → Day Counter screen → tap → Home
    → no → Home
```

### Settings

- "Show splash screen" toggle (default: on)
- "Start date" date picker (only visible when splash is enabled)
- "Display text" free text field. Hint text advertises `{date}` and `{days}` as template variables (the hint is encoded in ARB via gen_l10n placeholders because `{...}` is reserved by MessageFormat). Users may delete `{date}` from their template — the splash controller still ensures the date is shown by auto-prepending `{date} ` before any user-entered text that lacks it.
- "Button label" free text field

### Localization

Day counter label and "Enter" button label need entries in all three ARB files. The default display-text template (`On {date} start using Ledgerly`) is an English seed constant in `lib/data/repositories/user_preferences_repository.dart` — user overrides are not auto-translated (per the §1029 rule below). Date formatted locale-aware using `intl`.

---

## Wallet Transaction Sync (Phase 2 — not yet implemented)

> **Status:** This section describes the planned wallet sync feature. None of the code paths described here (`wallet_addresses` table, `ankr_service.dart`, `wallet_address_repository.dart`, `api_key_repository.dart`, `wallets/` feature) exist in the codebase yet. The `pending_transactions` table is ready for this feature (blockchain source rows), but the sync flow and wallet management UI are not implemented. Before building it, resolve the 18-decimal limit in [Money Storage Policy](#money-storage-policy).

### Overview

Users add EVM wallet addresses, each linked to a Ledgerly account. The app fetches token transfers via [Ankr's Advanced Multichain API](https://www.ankr.com/docs/advanced-api/token-methods/#ankr_gettokentransfers) and creates pending transactions for user review.

The sync flow is implemented as `domain/use_cases/wallet_sync_use_case.dart`, which orchestrates `AnkrService`, `WalletAddressRepository`, `TransactionRepository`, `PendingTransactionRepository`, and `CurrencyRepository` (to register unknown tokens on first sight). The `WalletsController` exposes a `sync()` command that invokes the use case and manages loading/error state only.

### Supported Chains

All chains supported by Ankr's `ankr_getTokenTransfers` endpoint: Arbitrum, Avalanche, Base, BSC, Ethereum, Fantom, Flare, Gnosis, Linea, Optimism, Polygon, Scroll, Stellar, Story, Syscoin, Taiko, Telos, Xai, X Layer, and associated testnets.

### Architecture

Direct API calls from the app to Ankr's JSON-RPC endpoint. No backend proxy. This preserves Ledgerly's local-first, no-sign-in philosophy. The Ankr API key is treated as a secret, wrapped by `SecureStorageService`, and accessed only through `ApiKeyRepository`.

### Wallet Management (Settings > Wallets)

- Add wallet: enter EVM address + optional label + select linked Ledgerly account
- List wallets with label, truncated address, linked account name
- Edit/delete wallets
- Each wallet shows last sync time

### Sync Flow

```text
App open (or manual refresh tap) → WalletsController.sync() → WalletSyncUseCase.execute()
  → for each wallet_address:
    → call AnkrService.getTokenTransfers(
        address: wallet.address,
        fromTimestamp: wallet.last_sync_timestamp ?? wallet.created_at,
        toTimestamp: now
      )
    → for each transfer:
      → skip if tx_hash already exists in pending_transactions or transactions
      → if token unknown, register it in `currencies` (is_token = true)
      → determine direction: `from_address = wallet` → expense (outflow); `to_address = wallet` → income (inflow). There is no `'transfer'` category type — the direction relative to the monitored wallet fully determines the transaction type.
      → insert into pending_transactions with source='blockchain', account_id from wallet, amount stored as integer minor units using token decimals
    → update wallet.last_sync_timestamp = now
```

**Trigger:** Auto-fetch on app open + manual refresh button. No background sync in Phase 2.

### Pending Transaction Review

- List all pending transactions, grouped by source
- Each row shows: amount, token symbol, chain, date, linked account
- User taps a pending transaction to: assign category + optional memo, then approve
- Swipe to reject (delete from pending)
- Bulk approve available for items that already have categories assigned

**Approve flow** — `ApprovePendingTransactionUseCase`: validate required fields (amount, category, account) → insert into `transactions` table (memo auto-generated from token/chain info if not provided) → delete from `pending_transactions`.

**Reject flow** — `RejectPendingTransactionUseCase`: delete from `pending_transactions`.

### API Key Management (Settings > Ankr API Key)

- Input field for Ankr API key
- Stored via `ApiKeyRepository` → `SecureStorageService` → `flutter_secure_storage`
- Wallet sync features disabled until key is provided
- Key is validated on save (test call to Ankr)

### Error Handling

- Network failure: show error snackbar, retain last successful sync timestamp
- Invalid API key: prompt user to re-enter
- Rate limit hit (30 req/min free tier): queue remaining wallets, retry after cooldown; retry logic lives in `WalletSyncUseCase`

---

## Cloud Backup (Phase 3 — shipped 2026-11-25)

> **Status:** Shipped 2026-11-25 for [#157](https://github.com/BigtoC/ledgerly/issues/157), designed 2026-11-19 ([design spec](docs/superpowers/specs/2026-11-23-cloud-backup-design.md)). Before the first release that ships it, three manual steps remain: run the two checks under [Open checks](#open-checks) and the spec's S3 `google_sign_in` checks on Android and iOS devices; register the OAuth clients under [Google Cloud Setup](#google-cloud-setup-one-time) and replace the placeholder client IDs (`GoogleAuthService._webClientId`, and `GIDClientID` with its URL scheme in `ios/Runner/Info.plist`); and set the consent screen to In production once the privacy page is live.

### Overview

Users can back up the whole database to their own Google Drive and restore it from Settings. The design follows WhatsApp's Google Drive chat backup: one snapshot per device, replaced on every backup and restored all-or-nothing. Backup is opt-in and off by default, and the app stays fully usable without a Google account. There is no Ledgerly account and no server: the file goes from the device straight to the user's Drive.

WhatsApp's own Google backup runs on a private Google endpoint bound to WhatsApp's signing certificate. The closest public equivalent is the Drive API's hidden `appDataFolder`.

### Decisions (2026-11-19)

| Decision        | Choice                                                                                                                                                                                                                                                                 |
|-----------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Provider        | Google Drive `appDataFolder` on Android and iOS, both under one Google Cloud project. Not iCloud and not Firebase/Supabase.                                                                                                                                             |
| Authentication  | The user's own Google account through `google_sign_in`, used only to grant the `drive.appdata` scope from Backup settings. It is not an app login. Disconnect signs out on this device only: it clears the stored email and sets `backup_frequency` to `off`. The grant stays, so other devices keep backing up. Removing Ledgerly's access everywhere is done on the Google Account's linked apps page; the app has no full revoke. |
| Encryption      | None. The file is a plain SQLite snapshot, protected by the user's Google account and Drive's server-side encryption. The Backup screen says the file is unencrypted, as CSV export does.                                                                              |
| Token storage   | The app stores no OAuth token. It stores only the connected account's email, in `user_preferences`. The Google SDKs hold the grant, and each run asks them for a fresh access token. No `flutter_secure_storage`. |
| Scope           | A one-way snapshot of the whole database: every table, including `user_preferences` and the `exchange_rates` cache. No merge and no multi-device sync, because only `transactions` has a `uuid` and deletes are hard deletes.                                          |
| Delete/restore  | Restore only from Settings, replacing all local data after a confirmation. One backup per device: upload the new one, check it, then delete the device's previous one. Turning automatic backup off keeps the Drive copy; deleting it is a separate action. Uninstalling leaves it in Drive. |
| Schedule        | Off (default), Daily or Weekly, plus "Back up now". Automatic backups run only while the app is open; there is no background task.                                                                                                                                      |
| App id          | Stays `com.example.ledgerly` on Android and iOS.                                                                                                                                                                                                                       |
| OS backups      | Android Auto Backup and iOS device backup stay on as a free fallback. `AndroidManifest.xml` sets no backup attributes, so Auto Backup's defaults include `app_flutter/ledgerly.sqlite`.                                                                                 |

Known trade-offs: the backup is unencrypted; there is no older generation to go back to, so a backup taken after an accidental delete replaces the good one; Android needs Google Play services; automatic backups wait until the app is opened; switching Google accounts hides the old account's backup.

### Backup

```text
"Back up now" tap, or an automatic backup that is due
  → VACUUM INTO a temp file under the cache directory
  → check it: PRAGMA quick_check, and user_version equals schemaVersion
  → write pending_backup_at = created-at
  → resumable upload to appDataFolder, with appProperties:
      schema version, app version, created-at (UTC), platform, device_id
  → write last_backup_at, clear pending_backup_at
  → delete this device's previous backup
  → delete the temp file
```

- The database uses SQLite's default rollback journal, not WAL. Copying `ledgerly.sqlite` while it is open can capture a half-written state, so the snapshot comes from the open connection: `VACUUM INTO` through `customStatement`, inside `exclusively` as Drift's own export does. It cannot run inside a transaction. The bundled SQLite (3.54.0, pinned by `pubspec.lock`) supports it.
- `appProperties` carry no financial data: no counts, totals or currency lists.
- If any step fails, the device's previous backup stays in Drive.

### Restore

```text
Settings → Backup → Restore on a listed backup
  → confirm: backup date, and "replaces all current data"
  → download to <documents>/ledgerly.sqlite.restore.part
  → check it: PRAGMA quick_check; reject user_version above schemaVersion
  → keep this device's device_id when the backup came from this device; otherwise
    write a new one. Give it this device's backup_account_email, this device's
    backup_frequency if it has one, and last_backup_at = the restore time; drop
    pending_backup_at
  → open it once with AppDatabase, which migrates it if user_version is below
    schemaVersion, and read the preferences bootstrap reads before its first frame;
    one this version cannot decode (such as a theme only a newer Ledgerly has) is
    newerSchema
  → rename it to ledgerly.sqlite.restore
  → close AppDatabase → run bootstrap() again with a new ProviderScope
  → bootstrap, before opening the database: rename ledgerly.sqlite-journal (if any) to
    ledgerly.sqlite.old-journal, ledgerly.sqlite to ledgerly.sqlite.old, and
    ledgerly.sqlite.restore to ledgerly.sqlite, then open
  → every step up to runApp passes: delete ledgerly.sqlite.old-journal, then
    ledgerly.sqlite.old, then launch
  → a step fails: close the database, delete the restored file and its journal, rename
    the .old files back, and start again; the first screen shows "Restore failed. Your
    previous data was kept." If the old database fails too, the error is rethrown
```

- If the process dies after staging, the next cold start finishes the restore.
- `ledgerly.sqlite.old` means the restored file has not yet passed a start, so bootstrap never needs an in-memory flag. Each file state an interrupted swap or rollback leaves is finished on the next start: `.restore` with or without `.old` finishes the swap, `.old` with no `ledgerly.sqlite` finishes the rollback, and `.old` beside `ledgerly.sqlite` is a restore still to confirm or roll back. A `-journal` always moves with its own database, so a hot journal is never rolled into the wrong file.
- The preferences check before staging is an earlier, clearer error on the Backup screen. It is no longer the only protection, so a startup read missing from it ends in the rollback, not a blank app.
- If the process dies during a rollback after the restored file is deleted, the next cold start finishes the rollback without the message; before that delete, the next start runs the restored file again. On the in-process restart path, if the old database fails too, the app stays on the blank interim frame, as before.
- The restored file has `first_run_completed = true`, so the first-run seed is skipped. Theme, locale, splash settings and the default currency come from the backup.
- Newer backups are rejected because Drift calls `onUpgrade` on a downgrade too. Ledgerly's steps are all `if (from < N)`, so none would run and the file would be stamped with the older version. The list shows them as not restorable (from `appProperties`), and the repository checks the file's own `user_version` before staging. Older backups migrate forward through the normal migration path.
- `bootstrapFor`'s in-process restart (`appRestartProvider`) closes `AppDatabase` and launches a new `ProviderScope` with fresh values for every one-shot `bootstrap()` override (theme, locale, default currency and the splash gate). [`docs/architecture/bootstrap.md`](docs/architecture/bootstrap.md) explains the interim frame it needs.
- Swapping the file must run in a service, because `lib/app/` may not import `path_provider`.

### Automatic backup

- Checked after the first frame, from the same hook as the app-update check, and when the app comes back from the background.
- Runs when this device is connected (`backup_account_email` is set), `backup_frequency` is not `off`, and `last_backup_at` is missing, in the future, or older than the period (20 hours for Daily, 6 days 20 hours for Weekly), and the silent authorization call returns a token for the connected account (checked with Drive `about.get`). On a device that is not connected the check stops at once, without calling Google. With no token, or another account's token, the backup is skipped and the Backup screen offers Reconnect.
- The triggers are imperative calls from the first-frame hook and `AppLifecycleListener.onShow`; the controller's working guard is the single owner of what has already been requested, so writing `last_backup_at` starts no backup. The Settings tile watches it only for its subtitle.
- No `workmanager`. A background Flutter engine cannot share the Drift connection (`drift_flutter`'s `shareAcrossIsolates` does not work across engines), and iOS may stop a background task after about 30 s.

### Settings > Backup

Route `/settings/backup` (modal push, root navigator, like import and export), opened from a tile in Settings → Data Management. The screen shows:

- Connect Google; once connected, the account's email and Disconnect (also offered when the account needs reconnecting or Drive cannot be reached), whose confirmation says it stops backups on this device only
- Automatic backup: Off, Daily or Weekly
- "Back up now", with the last backup's time and size
- The backups in the connected account, this device's and other devices', each with date, platform and app version, and Restore and Delete actions
- A note that the backup is unencrypted and stored in the user's Google account

Connecting shows backups made by other devices in the list; the app never deletes another device's backup.

After a successful Connect or Reconnect, if the account's newest backup is restorable and newer than this device's last backup (on a device that has never backed up, only while it holds no transactions), the screen asks whether to restore it. The offer never appears at launch or on its own; restore still runs only from Settings.

When automatic backup is on and this device's last backup is at least twice the period old, the Settings tile shows how long ago it was; when this device has no backup yet, the subtitle reads "This device has no backup yet."

### Architecture

- `data/services/google_auth_service.dart` wraps `google_sign_in` 7.x: `initialize` once with the Web client ID as `serverClientId`, interactive `authenticate` and `authorizeScopes` only from a user tap, silent `authorizationForScopes` for automatic runs.
- `data/services/google_drive_service.dart` calls Drive v3 REST over the shared `Dio`: `about.get` with `fields=user(emailAddress)` for the account check, `files.list` with `spaces=appDataFolder`, resumable upload with `parents: ['appDataFolder']`, `files.get?alt=media` and `files.delete`. It returns records and throws `DioException`, like `ExchangeRateService`, plus `FormatException` when `about.get` has no `emailAddress` or an upload returns no id and size; both reach the controller as `unknown`.
- `data/repositories/backup_repository.dart` owns the snapshot, checks, upload, pruning, download and staging. It needs no use case, because only one repository is involved.
- Settings live in `user_preferences` (see [Cloud backup keys](#user_preferences)), so there is no schema change.
- `ui/features/settings/backup/view_models/backup_controller.dart` is `keepAlive` and not a family, so an upload survives leaving the screen. `backup_state.dart` holds `idle | working(job) | failed(BackupFailure)`. `BackupFailure` is `noNetwork | storageFull | notAuthorized | newerSchema | corrupt | unknown` and lives in `domain/models/drive_backup.dart`, beside the `BackupException` that `BackupRepository` throws to carry it.
- `google_sign_in` joins the plugin bans in `import_analysis_options.yaml` for widgets, controllers, use cases and `app/`, and the layer-boundary test.
- Logs carry `${e.runtimeType}` only. Never log a `DioException`'s message (it carries URLs) or file names.

### Error Handling

- No network → `noNetwork`.
- Drive storage full → `storageFull`. Hidden app data counts toward the user's Google storage.
- Authorization missing or revoked, or a silent token for another Google account than the connected one → `notAuthorized`; automatic backups are skipped and the screen offers Reconnect.
- A backup deleted outside the app (the user can delete hidden app data from Drive) disappears from the list: the Drive listing is the source of truth, not `last_backup_at`.

In every case the device's previous backup is kept.

### Google Cloud Setup (one-time)

- One Google Cloud project with the Drive API enabled.
- OAuth consent screen: External, published as In production; in Testing, a user's grant expires after 7 days. The only scope is `drive.appdata`, which is non-sensitive, so the app needs no OAuth verification and has no 100-user cap.
- Homepage `https://ledgerlylab.com` and a privacy-policy page on that site, both required for an external app in production. The privacy page is `https://ledgerlylab.com/privacy/` (`site/src/content/docs/privacy.md`). It must say the backup goes to the user's own Drive, the developer cannot read it, and removing Ledgerly's access or uninstalling it does not delete the backups (with how to delete them). Verifying the domain in Google Search Console allows optional brand verification, so the consent screen shows Ledgerly's name and logo.
- OAuth clients, each registered once. Releases need no new registration while the package name and the release keystore stay the same.
  - Android release: `com.example.ledgerly` plus the SHA-1 of the release keystore.
  - Web: its client ID is passed as `serverClientId`, which Android's Credential Manager requires.
  - iOS: bundle id `com.example.ledgerly`. `GIDClientID` and the reversed-client-ID URL scheme go in `ios/Runner/Info.plist`; a misconfiguration crashes natively.
  - Android debug (optional): the SHA-1 of a developer's `~/.android/debug.keystore`. CI debug APKs get a new debug keystore on every run, so Google sign-in does not work in them.
- Publishing through Play Store with Play App Signing would add one more Android client for Google's signing certificate.

### Open checks

Run each check before the code that depends on it:

1. Do the Android and iOS clients in one project see the same `appDataFolder`? Google does not document it, and Android ↔ iOS restore depends on it.
2. Does closing `AppDatabase` and running `bootstrap()` again in-process rebuild the app cleanly?

### Tests

- Repository round trip: back up, change data, restore; every table matches the backup, except that `backup_account_email` keeps this device's value, `device_id` keeps it when the backup came from this device and is a new one otherwise, `backup_frequency` keeps this device's value when it has one, and `last_backup_at` is the restore time.
- A backup whose `user_version` is above `schemaVersion` is rejected.
- A staged `ledgerly.sqlite.restore` is applied at the next open; the old file and its `-journal` move to `.old` and `.old-journal`, and are deleted once startup passes.
- A startup failure after the swap puts the old file back, relaunches with the "Restore failed" message and leaves no `.old`; a failure with no swap, or of the old database after a rollback, rethrows. Every interrupted swap and rollback state recovers on the next start.
- The new backup is uploaded and checked before the device's previous one is deleted, and another device's backup is never deleted.
- `GoogleDriveService` list, upload, download and delete against a mocked `Dio`.
- Due-check logic with a fake clock; a launch with a backup due runs exactly one backup, and the `last_backup_at` write does not start another.
- Backup screen widget tests at 390 and 1000 wide and at 2× text scale.
- Device checks: a release-signed APK against the In-production consent screen, and `ios-nightly.yml` passing without creating a Podfile.

---

## Routing Structure

Navigation uses `go_router` with a `StatefulShellRoute` for the bottom navigation, so Home / Analysis / Settings preserve independent state when switching tabs.

```text
/                           redirect → /splash if splash_enabled else /home
/splash                     Day counter screen
/splash/preview             Splash preview (from Settings, top-level, fade transition)
ShellRoute (bottom nav)
  /home                     Home tab
    /home/add               Add Transaction (modal push)
    /home/edit/:id          Edit Transaction (modal push)
    /home/shopping-list     Shopping list screen
    /home/shopping-list/new      Add draft (modal, root navigator)
    /home/shopping-list/:itemId  Edit draft (modal, root navigator)
  /analysis                 Analysis tab (charts + search)
    /analysis/search/:categoryId  Category search detail (requires q + c query params)
  /settings                 Settings tab
    /settings/categories    Manage Categories
    /settings/about         About screen (modal push, root navigator)
    /settings/manage-accounts/new     New Account
    /settings/manage-accounts/:id     Edit Account
    /settings/pending       Pending transactions (every day)
    /settings/recurring     Recurring rules list
    /settings/recurring/new New recurring rule (modal push)
    /settings/recurring/:id Edit recurring rule (modal push)
    /settings/import        Import from CSV (modal push, root navigator)
    /settings/backup        Google Drive backup (modal push, root navigator)
```

- Add/Edit Transaction is a full-screen modal push (`MaterialPage` / `CupertinoPage`) so the calculator keypad has full vertical space.
- Manage accounts is opened imperatively from Settings via the Manage accounts tile and adaptive sheet/dialog; only `/settings/manage-accounts/new` and `/settings/manage-accounts/:id` are route-addressable.
- `/home/shopping-list/new` and `/home/shopping-list/:itemId` use `parentNavigatorKey: _rootNavigatorKey` so the shopping-list route stays mounted underneath the draft form. `new` is declared before `:itemId`, whose redirect sends non-parsable `:itemId` values to `/home/shopping-list`. Parsable-but-missing ids pop the modal immediately with a `ShoppingListEditResultMissingDraft` result so the parent list shows the "Draft not found" snackbar.
- The Home shopping-cart FAB is the only entry point to `ShoppingListScreen`; there is no ShoppingListCard on the Analysis tab.
- Splash → Home transition uses a fade `CustomTransitionPage` to preserve the hnotes-style reveal.
- Root `redirect:` reads `splash_enabled` from `user_preferences`; no splash route is visited when disabled.
- Pending transactions are reviewed inline on Home via `PendingSection`, which shows the selected day's rows. The pending badge on Home triggers an inline expansion. `/settings/pending` lists every pending row from every day, with the same approve and swipe-to-skip actions. Both screens' snackbars come from `PendingSnackBars`, mounted above the shell.
- Recurring rule management lives at `/settings/recurring` with create/edit routes pushed modally.

---

## MVP Screens & User Flow

### Navigation

- Bottom navigation on phone: Home, Analysis, Settings (switches to `NavigationRail` on ≥600dp — see Adaptive Layouts)
- Home FAB opens Add Transaction
- Categories is a secondary management screen opened from Add/Edit Transaction or Settings > Manage Categories
- Splash screen is the initial route when enabled (before bottom navigation)

### First-run Defaults

- On first launch, seed common fiat entries into `currencies`, all default account types (Cash, Investment), one `Cash` account (type = `accountType.cash`) with `opening_balance_minor_units = 0`, and all default categories
- `default_currency` starts from device locale (resolved via `LocaleService`), can be changed in Settings, and is used for new account defaults
- `default_account_id` is seeded to the id of the Cash account created during first-run seeding, so the user's first Add Transaction entry auto-selects the Cash account without requiring a visit to Settings > Manage Accounts
- `splash_enabled = true` by default; first launch redirects to date picker before showing splash
- After splash, Home opens in an empty state with primary CTA `Log first transaction`
- Users can complete their first transaction without visiting Analysis, Categories, or Settings

### Screens

1. **Splash Screen** — Day counter with hnotes-style visual design, tap to enter Home
2. **Home Screen** — Day-navigation row (prev ◀ date pill ▶ next, `Jump to today` on the right) above a summary card per currency group: `Day net` and `Month net` (signed, green when positive, red when negative), an income-vs-expense ratio bar, and `Income` / `Expense` tiles; auto-converted totals in `default_currency` when exchange rates are available. Below the card, the transaction list shows **one day at a time**, with prev/next day navigation to walk through days that have activity (empty gap days are skipped). Today is the default day on cold start. Empty-state CTA, FAB to add transaction, inline pending-approval section for recurring rules.
3. **Add/Edit Transaction** — calculator-style keypad for amount, category picker (icon grid of expense then income categories; the picked category sets the transaction type), account selector with currency indicator, date picker, memo field for optional free-form detail (once a category is selected, up to 10 recently used distinct memos from that category appear as chips below it, with a "More" chip for the rest; tapping one fills the memo and switches the account to the one that memo's most recently saved transaction used, unless that account is archived. If the account's currency differs and the currency was not picked by hand, the currency follows it and the amount is cleared without a confirmation. The account tile plays a ripple whenever it switches from one account to another), save; delete only in edit mode. In add mode, an inline "Add to shopping list" action below the memo field captures the current form state as a draft and returns to the caller without creating a transaction.
4. **Analysis Screen** — A pinned 64-high app bar holds the title, the account filter pill and a search button that grows into a memo search field; while a query is active its results replace the charts. Below it, `ChartsSection` stacks a period track (Day · Week · Month · Year · All) with a period navigator, then cards: a summary card whose Expense / Income tiles pick the chart type and show both totals, a ratio bar and the period's net; a breakdown card with Category / Account / Currency chips, a donut and ranked rows; a trend card (hidden on Day) with daily or monthly bars, an average line and a slice filter chip; and, when a slice is selected, a transactions card with tap-to-edit and swipe-to-delete with undo. All covers every month from the first transaction to now. On Day, Week, Month and Year the navigator's date label opens a period picker (a sheet, a dialog at 600dp and wider) that jumps straight to any day, week, month or year from the first record to now, drilling up to months and years from its title. The account filter (picked from a sheet, a dialog at 600dp and wider, listing accounts with their share of the period's total) narrows every card to one account. Selection is coordinated through `SelectedSlice`; the screen's exact colours, motion and text styles come from `AnalysisColors`.
4a. **Manage Accounts** (Settings > Manage Accounts, adaptive sheet/dialog) — Active accounts list with tracked balances in native currency. Add account, manage account types, set default account, archive account. Opened via the ManageAccountsTile in Settings. New and edit routes are `/settings/manage-accounts/new` and `/settings/manage-accounts/:id`.
4b. **Shopping List Screen** (`/home/shopping-list`) — Full draft list sorted newest first. Accessed from the Home shopping-cart FAB. Swipe-delete or icon-button delete with a 4-second undo snackbar. Tapping a row opens the draft in the reused transaction form. A bottom-right add button (shown with drafts and when empty) and the empty-state CTA open `/home/shopping-list/new`, the transaction form in add-draft mode, where every Save adds a draft; the list then shows the "Draft saved" snackbar. Delete is the only mutation on this screen itself.
5. **Categories Screen** — List categories grouped by expense/income, add/edit/reorder/archive
6. **Settings Screen** — Theme toggle (light/dark), language selector, default account, default currency, manage categories, manage recurring rules, Google Drive backup (Data Management), pending transactions (Data Management; a red dot shows while any pending row awaits approval), splash screen settings, about screen, new-version badge (in-app APK download + install when a newer GitHub release exists)
7. **Recurring Rules Screen** (`/settings/recurring`) — List of recurring rules with create/edit/archive. Create/edit form reuses transaction-form widgets for visual parity.
7a. **Pending Transactions Screen** (`/settings/pending`) — Every pending row from every day, newest date first, in Home's `PendingTile`: tap the circle to approve, swipe left to skip once with a 4-second undo. Approving here does not move Home's selected day.
8. **About Screen** (`/settings/about`) — App version, links, changelog

### Add/Edit Interaction Rules

- There is no expense/income toggle: the transaction type comes from the picked category, and the category field shows it next to the name (for example "Investment · Income")
- Category picker takes 90% of the screen height and shows all visible expense categories, then all visible income categories below them, in an icon grid of five per row; a label too long for its tile shrinks to fit on one line instead of wrapping
- Default account uses the user's configured default account, otherwise the last used active account
- Transaction currency is an explicit field in the add and edit flows; seeded from the selected account's default but independently overridable by the user. Changing currency with a non-zero amount requires confirmation and clears the entered amount
- Date defaults to today
- Save stays disabled until amount is greater than zero and both category and account are selected
- Leaving with unsaved changes shows a confirm-discard dialog
- Save failure keeps the form open and shows an error snackbar; successful save returns to Home and places the new transaction at the top of the list
- **Shopping-list draft rules:** the "Add to shopping list" action requires account + expense category + date (amount is optional). "Save draft" in edit mode, the keypad's Save there, and both Saves in add-draft mode (`/home/shopping-list/new`) follow the same minimum requirements. Add-draft mode's category picker lists expense categories only. "Save to transaction" additionally requires amount > 0. Income-category drafts are rejected at the repository layer regardless of UI state. Archived account/category references show an inline warning; draft save remains allowed but conversion is blocked until archived references are replaced. Zero-amount drafts persist `draft_amount_minor_units = null` / `draft_currency_code = null`; the visible currency reseeds from the selected account on next open.

### Screen States

- **Splash:** shows day count when configured, date picker redirect when no start date set, skipped when disabled
- **Home:** cold start pins the day to today and shows a skeleton row; `No transactions yet` empty state on first run; per-day empty card (`No transaction`) on a day with no activity when the user lands on a gap day; grouped summary chips when multiple currencies are present with a `Multiple currencies` note when more than 2 groups are present; `Jump to today` button appears when the selected day differs from today; inline pending-approval section when recurring rules have generated entries; prev/next advance by one calendar day; prev disables at the date-picker floor (year 1900), next disables at today
- **Add/Edit Transaction:** inline validation for missing amount/category/account, confirm-discard dialog, save-error snackbar
- **Manage Accounts (Settings):** if no active account exists, show `Create account` CTA and block transaction save until one exists
- **Categories:** if a type has no visible categories, show `Create category` CTA; used categories can be archived but not deleted
- **Pending Transactions:** `No pending transactions.` when no row awaits approval, including while the only row is inside its skip-undo window; the Home load-error text when the stream fails

### Primary User Flow (Recording an Expense)

```text
Home → tap FAB → Add Transaction screen
  → Expense selected by default
  → enter amount on calculator keypad
  → select category from icon grid
  → default account preselected, change if needed
  → date defaults to today, tap to change
  → optional: add memo
  → tap Save → returns to Home with the day pinned to the new transaction's date and the new entry visible at the top of that day's list
```

### Shopping List Draft Flow

```text
Home → tap FAB → Add Transaction screen
  → fill in category, account, optional amount, date
  → tap "Add to shopping list" → draft saved, form closes, returns to caller

Home → tap shopping-cart FAB → Shopping List Screen
  → tap the add button (or the empty-state CTA) → "Add to shopping list" form
    → fill in expense category, account, optional amount, date
    → tap Save (AppBar or keypad) → draft saved, returns to list with "Draft saved"
  → tap a draft row → draft opens in Edit Draft form
    → adjust fields as needed
    → tap "Save draft" → draft updated, returns to list
    — or —
    → tap "Save to transaction" → draft converted atomically, transaction created, draft removed, returns to list
  → convert appears on Home under the transaction's date

Shopping List Screen → swipe or tap delete icon → row hidden immediately
  → undo snackbar for 4 seconds → tap Undo → row restored, no repository write
  → timer expires → repository delete commits
```

### Wallet Sync Flow (Phase 2)

```text
App open → WalletsController.sync() → auto-fetch transfers for all configured wallets
  → new transfers appear as pending transactions
  → user sees badge on Home → taps to open Pending Transactions screen
  → reviews each: assign category, optional memo → Approve
  → approved transaction appears in Home list under the linked account
  → unwanted transfers → swipe to Reject
```

### Management Rules

- Used categories keep their current type forever; if a user needs a category under the opposite type, they create a new category instead
- Archived accounts and categories are hidden from pickers but remain visible in management screens and historical records
- Recurring rules use archive-instead-of-delete; existing pending items survive archival
- Account transfers and credit-card payoff flows are deferred to Phase 2/3

### UX Decisions

- Calculator-style keypad for amount entry — faster than keyboard, standard in finance apps
- Category picker as icon grid — visual, quick selection
- Home screen sorted newest-first by default
- Home summary stays a single compact strip, not a dashboard of generic metric cards
- Home transaction rows: tap to edit, delete from the edit screen (with a confirm dialog); a horizontal swipe anywhere on Home, including over the list, switches the day
- Summaries show auto-converted totals in `default_currency` when exchange rates are available, with original-currency amounts preserved
- Pending transactions are reviewed inline on Home for the selected day — keeps the main transaction list clean while making approval frictionless. Settings › Pending transactions lists every day's rows in one place

---

## Adaptive Layouts

Ledgerly is phone-first but must not break on larger form factors. A single breakpoint at **600dp** (`>= 600` is wide) switches between compact and expanded layouts. The shell and form routes read `LayoutBuilder` constraints; modal pickers and sheets read `MediaQuery.sizeOf`. [`docs/architecture/ui-and-layout.md`](docs/architecture/ui-and-layout.md#adaptive-breakpoint) lists every switch.

| Region               | <600dp (phone)        | ≥600dp (tablet/foldable)                       |
|----------------------|-----------------------|------------------------------------------------|
| Primary navigation   | `NavigationBar`       | `NavigationRail` (left)                        |
| Home                 | Single-pane list      | **[Pending]** Two-pane: list left, selected-day detail right. Not built; Home is single-pane at every width |
| Add/Edit Transaction | Full-screen modal     | Constrained dialog (max 560dp wide)            |
| Category picker      | Modal bottom sheet    | Constrained dialog (max 560dp wide)            |

Orientation policy:
- Phone: portrait-primary; landscape allowed but not optimized (calculator keypad reflows)
- Tablet: both orientations supported via the adaptive breakpoint above

iOS safe-area and Android gesture insets are handled at the `Scaffold` level; no widget computes insets manually.

---

## Layout Primitives

The following screens have known unbounded-constraint or keyboard-interaction hazards. The PRD specifies the required widget structure to avoid them.

### Home screen

Home shows one day at a time. Use `CustomScrollView` with slivers to combine the day-navigation header, the summary strip, and the selected day's transaction list without nesting a `ListView` inside a `Column`:

```text
CustomScrollView
  ├─ SliverToBoxAdapter  — day navigation header (prev ◀  {selectedDate}  ▶ next · Jump to today)
  ├─ SliverToBoxAdapter  — currency-grouped summary strip
  ├─ SliverList          — transaction rows for the selected day (reverse-chronological)
  └─ SliverPadding       — bottom FAB clearance
```

The prev/next controls advance by one calendar day at a time. The selected-day transactions come from `watchByDay(selectedDay)`. A per-day empty card appears when the selected day has no transactions; the first-run empty state remains distinct. The summary strip reflects the selected day's totals and month-to-date net; the header's `Jump to today` button is enabled when the selected day differs from today.

### Add/Edit Transaction

Calculator keypad pinned to the bottom, form above, keyboard does not cover the keypad:

```text
Scaffold(resizeToAvoidBottomInset: false)
  └─ SafeArea
      └─ Column
          ├─ ConstrainedBox(max: height − CalculatorKeypad.minHeight)
          │   └─ SingleChildScrollView (amount display; category | account; currency | date; memo)
          └─ Expanded → CalculatorKeypad (bottom-aligned)
```

Category and account share one row, and currency and date the row below, as half-width tiles without a chevron. The form takes its natural height and the keypad's keys shrink to fit the height left over, so on a typical phone the form does not scroll. The form scrolls only when even the smallest keys leave too little room (short phones, landscape, large text); the keypad is never pushed off screen.

The keypad is a 5 × 4 grid, like a phone calculator:

```text
 AC    %    ⌫    ÷
  7    8    9    ×
  4    5    6    −
  1    2    3    +
Save   0    .    =
```

- **AC** clears the amount, as long-pressing ⌫ does. **%** turns the operand being typed into a percent (see `amount_formula` under the data model). Digits and `.` after `%` are ignored; ⌫ removes the `%`.
- **=** finishes the calculation. It is enabled only while an expression is pending. The amount display has no `=` of its own.
- **Save** saves what the page is editing and is disabled while that save isn't allowed. On Add/Edit Transaction it saves the transaction (disabled while `canSave` is false), and the AppBar Save stays. In shopping-list draft edit mode it saves the draft back to the list, as "Save draft" does (disabled while `canSaveDraft` is false); it never converts the draft. In add-draft mode (`/home/shopping-list/new`) it and the AppBar Save add a new draft, under the same rule. On the recurring rule form it saves the rule.
- Five rows share the height four rows of 48–56dp keys took before the fifth row was added (`CalculatorKeypad.minHeight` is unchanged), so key faces are about 37–43dp tall, below the 48dp tap target (see *Accessibility*). Key labels use `titleMedium` and keep the 1.5× text-scale clamp.
- **Presses** (issue #159). A key takes presses over its whole grid cell: the 4dp around its face and the face's clipped corners go to that key, so no press falls between two keys. Every finger is a tap of its own, so a second finger on a key still held enters it again. A press enters when its finger lifts, or as soon as another finger lands on a key, so keys enter in the order they were pressed; a held Save or AC is entered the same way. A press survives its finger drifting up to 48dp and is cancelled beyond that. A stylus counts as a finger; a mouse keeps the plain `InkWell` tap.

### Category picker

Icon grid inside a modal bottom sheet; uses `SliverGrid` to lazily render with proper constraints:

```text
ModalBottomSheet
  └─ CustomScrollView
      └─ SliverGrid      — category tiles
```

### Constraint rule

All scrollable regions must survive a 2× text scale (`MediaQuery.textScalerOf`). Fixed-height widgets (keypad, day counter) declare a max-scale clamp or reflow into multiple lines.

---

## Icon & Color Registry

Categories store `icon` as a string key and `color` as a palette index. The actual `IconData` and `Color` values are resolved at render time from compile-time registries in `core/utils/`:

- `core/utils/icon_registry.dart` — `Map<String, IconData>` mapping string keys to `Icons.*` from `package:material_ui`. Unknown keys fall back to `Icons.category`. `kIconGroups` places every key in exactly one `IconGroup` (Food, Drinks, Transport, Shopping, Entertainment, Home, Electronics, Medical, Income, Other); the category icon picker shows one titled section per group, in that order.
- `core/utils/color_palette.dart` — ordered `List<Color>` of MD3-compatible category colors. `categories.color` is the index into this list. Palette additions append; existing indices never change.

This avoids storing raw `IconData` symbols or ARGB ints in the DB (both fragile across Flutter / Material updates) while keeping categories portable across future backup/restore.

---

## Error Handling Pattern

Errors propagate through the layers with typed boundaries:

- **Services** throw typed exceptions (`AnkrApiException`, `RateLimitException`, `DatabaseException`). No swallowing.
- **Repositories** either re-throw or wrap lower-layer exceptions; they never catch-and-return-null. They throw rather than return results because Drift rolls back a `db.transaction` only when an exception escapes it.
- **Use cases (Phase 2)** catch and translate to domain-level errors (`WalletSyncFailure.rateLimited`, `.network`, `.invalidKey`).
- **Controllers** report a failure in one of four ways, chosen by when it happens:
  - **Reads** use Riverpod's `AsyncValue<State>`; errors become `AsyncError(error, stack)`, which the widget renders as an error state.
  - **Commands** return a Freezed sealed outcome declared in the slice's `*_state.dart`, for example `ArchiveCategoryOutcome.ok | .hasActiveRecurringRule | .failed`. The controller catches every failure at the command boundary. It maps the typed repository exceptions the user must see to their own variants, logs anything else as `${e.runtimeType}` and returns `.failed`. A command that returns an outcome never throws. A variant exists only when the widget does something different for it, and data the caller needs, such as a saved row's id, rides in the success variant.
  - **Effects** (`setEffectListener` with a sealed `*Effect` class) carry failures that arrive after the command has returned, such as a delete that commits when its undo window closes. If the controller outlives its screen during that window, the screen's listener captures only the messenger and the message, and `dispose` rebinds it without clearing other snackbars, so the failure still shows, queued behind any live Undo.
  - **State variants** carry the failure of a long-running flow that renders its own progress, such as CSV import and export, app update and form hydration.
- **Widgets** render three states (loading / data / error) and `switch` on command outcomes to choose a message: a snackbar or inline message for recoverable actions (save failed), a full-screen error state for unrecoverable reads.

No `try/catch` in widgets. No unhandled `Future` anywhere: a widget either awaits a command and handles its outcome, or uses `unawaited(...)` only on a command that cannot throw. After an `await`, a widget checks `mounted` (or `context.mounted`) before it touches `setState`, `context` or its `ref`. A SnackBar action can outlive the widget that showed it, so it never calls that widget's `ref` once the widget is unmounted.

---

## Accessibility

- WCAG AA contrast for all text, including rainbow-gradient splash text and category tiles
- Minimum 48×48dp tap targets for FAB, swipe actions, category tiles. Exception: calculator keypad key faces are about 37–43dp tall, because the 5 × 4 grid fits five rows into the height four rows had (issue #144). They are wider than 48dp on a phone, and a key takes presses over its whole cell, about 45–51dp tall (issue #159).
- `Semantics` labels on icon-only buttons (FAB, delete, undo snackbar action)
- Dynamic text scaling respected up to 2×; splash day counter uses `AutoSizeText` or clamps at 1.5× to preserve layout
- `MediaQuery.boldText` respected in list rendering
- With the platform's Reduce Motion setting on (`MediaQuery.reduceMotionOf`, iOS), the Home day switch and the Analysis period switch do not slide: the new body appears in place. Route transitions are unchanged.
- Screen reader order verified on Home and Add Transaction screens

---

## Pagination

MVP supports up to **10,000 transactions** rendered via Drift streams + `ListView.builder` (or slivers, per Layout Primitives). Beyond that, perceived scroll performance degrades because the full list is held in memory even though widgets render lazily.

- MVP: document the 10k cap; no pagination
- Phase 2: introduce cursor-based pagination in `TransactionRepository.watchPage(cursor, limit)` before the user-visible threshold is reached
- Phase 3: archive-to-cold-storage strategy tied to CSV export / cloud backup availability

This is an explicit decision; don't premature-optimize, but don't pretend the limit doesn't exist.

---

## Internationalization

Using Flutter's `intl` package with ARB files:

```text
l10n/
  app_en.arb            # English (template)
  app_zh.arb            # Base Chinese fallback — required because zh_CN / zh_TW
                        # include a country code; flutter_localizations demands a
                        # bare `zh` fallback or codegen fails.
  app_zh_TW.arb         # Traditional Chinese
  app_zh_CN.arb         # Simplified Chinese
```

Localized elements:
- All UI labels, buttons, messages
- Seeded category labels via `l10n_key`
- Date formats (locale-aware)
- Number/currency formats (locale-aware, using each transaction/account currency in MVP and default-currency conversion labels in Phase 2). All formatting funnels through `core/utils/money_formatter.dart`.
- Splash screen default display text and button label
- Pending transaction labels and review UI (Phase 2)
- Wallet management labels (Phase 2)

Locale fallback policy:
- Keep `app_zh.arb` as the required bare-`zh` fallback file for Flutter codegen.
- Runtime locale resolution maps Chinese locales by script/region before falling back: `zh_TW`, `zh_HK`, `zh_MO`, and other Traditional Chinese locales resolve to `zh_TW`; `zh_CN`, `zh_SG`, and other Simplified Chinese locales resolve to `zh_CN`.
- When the runtime cannot determine script or region for a Chinese locale, fall back to English.

User-renamed categories are not auto-translated after rename; they display the user's chosen label in every locale. Custom splash display text and button labels are not auto-translated.

---

## Theme

Material Design 3 with `ColorScheme.fromSeed()` for both light and dark variants.

- `ui/core/theme/app_theme.dart` — defines `lightTheme` and `darkTheme` ThemeData
- `ui/core/theme/color_schemes.dart` — custom ColorScheme definitions
- `ui/core/theme/analysis_colors.dart` — the Analysis screen's light and dark tokens (`AnalysisColors`, a `ThemeExtension` registered on both themes), its motion constants (`AnalysisMotion`) and its text helper (`analysisText`)
- Theme preference stored in `user_preferences` via `UserPreferencesRepository`
- A Riverpod provider watches the preference and rebuilds MaterialApp on change
- Splash screen respects current theme for native splash; day counter screen uses its own visual style (sun background, rainbow gradient) independent of theme

---

## Security & Privacy

- MVP is local-first and does not require sign-in or cloud services
- Sensitive data includes transactions, memos, account names, balances, category names, and wallet addresses (Phase 2)
- The Drift database lives inside the app sandbox. Before release, validate platform file-protection settings on both iOS and Android and do not write financial data to logs
- Phase 2 secret management:
  - `flutter_secure_storage` is wrapped by `SecureStorageService` in `data/services/`.
  - `ApiKeyRepository` is the only component that reads or writes the Ankr API key.
  - Controllers request the key via the repository; they never touch secure storage directly.
- Wallet addresses are stored in the local database only; no server-side storage
- MVP stores no remote tokens. Phase 2 introduces the Ankr API key as the first secret requiring secure storage.
- Phase 2 currency-price requests send currency pairs and conversion metadata only; they must not include user memos, categories, or other transaction text
- The app-update check sends a fixed GitHub `releases/latest` GET (Android only, once per launch, and once more after an in-process restore restart) and downloads the release APK only on a user tap; neither request includes any user or transaction data
- App lock remains future work. MVP baseline relies on OS device security plus sandbox/file-protection settings rather than an in-app passcode
- Future CSV import/export must be explicit user actions with schema validation, malformed-row handling, formula escaping, and clear warnings that exported CSV files are portable unencrypted data. CSV import has no size or row cap (decided 2026-10-30): it parses off the UI isolate and inserts in chunks inside one all-or-nothing transaction. CSV export (2026-10-30) runs only on a button tap, saves through the system save dialog, prefixes category, account and memo text that starts with `= + - @`, tab or CR with `'`, warns on screen that the file is unencrypted, and deletes the iOS picker's temp copy
- Cloud backup (Phase 3, decided 2026-11-19; see [Cloud Backup](#cloud-backup-phase-3--shipped-2026-11-25)) is opt-in. The user's own Google account grants only the `drive.appdata` scope, and the whole database goes unencrypted to that account's Drive `appDataFolder`. It is the first request the app itself starts that carries financial data, so the Backup screen says the file is unencrypted. The app stores no OAuth token (only the connected account's email, which is therefore also in the Drive backups and in OS backups), backup metadata carries no financial data, and restore is an explicit action in Settings. Android Auto Backup and iOS device backup, which also hold the unencrypted database, stay on

---

## Testing Strategy

Tests are organized by **architectural layer**, not by feature. This mirrors the implementation workflow and makes layer coverage gaps obvious.

### Service Tests (`test/unit/services/`)

- Primarily Phase 2: `AnkrService` response parsing, `ExchangeRateService` fetch + error shapes, `AppReleaseService` release parsing + download, `ApkInstallerService` channel calls
- Mock `Dio` / HTTP client; assert raw JSON → typed return values
- `SecureStorageService` uses an in-memory fake implementation
- `AppDatabase` is not unit-tested directly; repositories exercise it via the in-memory Drift constructor

### Repository Tests (`test/unit/repositories/`)

- Use Drift's in-memory database
- Assert domain-model transformation (Drift row → Freezed model)
- Assert business rules: category type locking after first use, archive-instead-of-delete when referenced, currency FK integrity, integer minor-unit arithmetic
- Assert reactive streams emit on insert/update/delete
- Migration tests: run `MigrationStrategy.onUpgrade` from v1 → v2 on a seeded DB; assert data is intact and new columns have defaults

### Use Case Tests (`test/unit/use_cases/`) — Phase 2

- Mock repositories and services
- `WalletSyncUseCase`: happy path, duplicate tx_hash dedupe, partial failure (1 of N wallets fails), rate-limit retry, timestamp window correctness, auto-registration of unknown tokens
- `ApprovePendingTransactionUseCase`: insert-then-delete atomicity, missing-category rejection

### Controller Tests (`test/unit/controllers/`)

- Mock repositories (or use cases in Phase 2) via Riverpod `ProviderContainer` overrides
- Assert state transitions: loading → data, loading → error, command → new state
- Assert command outcomes: one test per outcome variant of each command, instead of expecting a thrown exception
- Assert presentation transformation: grouping, summary aggregation, badge-count derivation

### Utility Tests (`test/unit/utils/`)

- `money_formatter` — correct minor-unit → display conversion per currency (USD cents, JPY zero-decimal, ETH wei), locale grouping
- `date_helpers` — day boundary math, locale-aware formatting
- Splash day count calculation, template variable substitution (`{days}`, `{date}`)

### Widget Tests (`test/widget/`)

- Override controller provider with a test double; assert rendering per state variant
- Splash screen: rendering per state through controller overrides (no golden tests)
- Home: first-run empty state, grouped-by-currency summary strip, horizontal swipe switches the day
- Add Transaction: keypad input, picking an income or expense category, validation
- Category/Account: create, archive, reorder, empty-state CTAs
- Settings: theme, locale, default-currency updates, splash settings
- Phase 2: pending badge, pending list approve/reject actions, wallet add/edit/delete

### Integration Tests (`test/integration/`)

- Full stack with in-memory Drift
- First launch → seed defaults → splash date picker → splash → Home → add transaction → verify DB row
- Subsequent launch with splash enabled: splash → Home
- Subsequent launch with splash disabled: straight to Home
- Multi-currency flow: create second account with different currency → add transactions → verify Home groups totals by currency
- Archive flow: archive used category/account → hidden from pickers but visible in management screens
- Phase 2: add wallet → sync → pending appears → approve → visible in Home
- Phase 2: reject pending → removed from pending, absent from transactions

### Key Testing Decisions

- Drift's in-memory database makes repository and rule tests fast
- Riverpod's `ProviderContainer` overrides provide clean DI at every layer
- `mocktail` for controller and use case tests where a full DB setup is unnecessary
- Ankr API calls mocked in all tests; no live API calls in the test suite
- Migration tests run against every committed schema snapshot in `drift_schemas/`

---

## Dependencies

Versions below are the tested resolvable set under Flutter **3.50.3** (Dart 3.14.3). Keep `pubspec.yaml` in sync with this table — any version bump needs to round-trip `flutter pub get` and `dart run build_runner build` before landing here.

### Core (MVP)

| Package                  | Version     | Purpose                                                                    |
|--------------------------|-------------|----------------------------------------------------------------------------|
| `flutter_riverpod`       | `^3.5.0`    | State management                                                           |
| `riverpod_annotation`    | `^4.0.8`    | Provider code-gen annotations                                              |
| `drift`                  | `^2.35.3`   | Database ORM                                                               |
| `drift_flutter`          | `^0.3.1`    | Flutter SQLite integration                                                 |
| `path_provider`          | `^2.1.6`    | DB file path location; update APK download directory; Google Drive backup  |
| `go_router`              | `^18.1.4`   | Navigation/routing (`StatefulShellRoute`)                                  |
| `freezed_annotation`     | `^3.1.0`    | Immutable data model annotations                                           |
| `json_annotation`        | `^4.12.0`   | JSON serialization annotations                                             |
| `material_ui`            | `^1.11.0`   | Material widgets (replaces the deprecated `package:flutter/material.dart`) |
| `cupertino_ui`           | `^1.1.6`    | Cupertino widgets (`CupertinoPage` for modal routes in `router.dart`)      |
| `flutter_localizations`  | sdk         | i18n framework (gen-l10n output; `material_ui`'s delegates build on it)    |
| `intl`                   | `^0.20.2`   | Localization utilities + `NumberFormat`                                    |
| `flutter_slidable`       | `^5.2.0`    | Swipe actions on list items                                                |
| `package_info_plus`      | `^10.2.2`   | App version info (About screen, app-update check)                          |
| `webview_flutter`        | `^4.14.1`   | In-app browser (About screen links)                                        |
| `url_launcher`           | `^6.3.3`    | System browser launcher                                                    |
| `flutter_native_splash`  | `^2.4.8`    | Native pre-Flutter splash screen (dev-only import; see Dev Dependencies)   |

### Phase 2 Additions (shipped)

| Package         | Version   | Purpose                                                                                              |
|-----------------|-----------|------------------------------------------------------------------------------------------------------|
| `dio`           | `^5.11.1` | HTTP client (exchange-rate fetching, app-update release check and APK download, Google Drive backup) |
| `fl_chart`      | `^1.3.0`  | Pie + daily bar charts (Analysis tab)                                                                |
| `crypto`        | `^3.0.8`  | SHA-256 check of downloaded app-update APKs                                                          |
| `file_selector` | `^1.1.0`  | System file picker (Fortune City CSV import)                                                         |
| `file_picker`   | `^13.3.3` | System save dialog (CSV export); Swift Package Manager on iOS, no CocoaPods                          |
| `csv`           | `^8.0.0`  | RFC 4180 decoding and encoding (CSV import and export)                                               |

### Phase 3 Additions (shipped)

| Package          | Version  | Purpose                                                           |
|------------------|----------|-------------------------------------------------------------------|
| `google_sign_in` | `^7.2.0` | Google account grant for the `drive.appdata` scope (cloud backup) |

### Deferred (Not yet shipped)

| Package                  | Phase   | Purpose                              |
|--------------------------|---------|--------------------------------------|
| `flutter_secure_storage` | Phase 2 | Secure API key storage (wallet sync) |
| `local_auth`             | Future  | App lock                             |

### Dev Dependencies

| Package                 | Version   | Purpose                                                                                                                                                               |
|-------------------------|-----------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `build_runner`          | `^2.17.1` | Code generation runner                                                                                                                                                |
| `drift_dev`             | `^2.35.2` | Drift code generation + schema dump                                                                                                                                   |
| `freezed`               | `^4.0.3`  | Freezed code generation                                                                                                                                               |
| `json_serializable`     | `^6.15.2` | JSON code generation — not used yet; see note                                                                                                                         |
| `riverpod_generator`    | `^4.0.10` | Riverpod code generation                                                                                                                                              |
| `riverpod_lint`         | `3.2.0`   | Riverpod-specific lints — analysis-server plugin under `plugins:` in `analysis_options.yaml`, not a pubspec entry; see note                                           |
| `mocktail`              | `^1.0.5`  | Mocking for tests                                                                                                                                                     |
| `fake_async`            | `^1.3.3`  | Async time control for tests                                                                                                                                          |
| `yaml`                  | `^3.1.4`  | Reads `import_analysis_options.yaml` in the layer-boundary test; see note                                                                                             |
| `flutter_lints`         | `^6.0.0`  | Static analysis                                                                                                                                                       |
| `flutter_native_splash` | `^2.4.8`  | Splash asset codegen CLI (`dart run flutter_native_splash:create`); never imported at runtime, so it lives in dev deps even though it's listed under Core (MVP) above |

**Layer-boundary check note.** `import_lint` is not a dependency. `0.1.6`, the only release that resolved, enforced nothing: it matched the `^lib/...` rules against absolute paths and always exited 0. `2.x` pins `analyzer ^12.1.0`, which conflicts with `freezed 4.0.3` (`>=14.0.0`). `test/unit/architecture/layer_boundaries_test.dart` enforces the rules in `import_analysis_options.yaml` instead, using `yaml` to read them, and CI runs it as its own step. Violations that predate the check sit in that file's `baseline:`; new ones, and baseline entries that no longer occur, fail the test.

**`riverpod_lint` version note.** `riverpod_lint 3.1+` is an `analysis_server_plugin`. The analysis server resolves it from `analysis_options.yaml`, not from `pubspec.yaml`. On Dart 3.14 the server asks for `analysis_server_plugin ^0.3.21-dev`, and `3.2.0` (released with Riverpod 3.5.0) loads against `analysis_server_plugin 0.3.26` and analyzer 14; `3.1.9` loads too (on Dart 3.12 only `3.1.4` did; see the comment above `plugins:` in `analysis_options.yaml`). Its diagnostics appear in `dart analyze` and the IDE. CI runs `dart analyze --fatal-infos`, which waits for the plugin, so `riverpod_lint` warnings fail the build. A version that fails to resolve is skipped silently: `dart analyze` prints no plugin error and simply reports no `riverpod_lint` diagnostics, so a plugin-error check alone does not catch it. CI therefore also runs `tool/check_riverpod_lint.sh`, which adds a temporary violation (a public field on a `Notifier`, which `avoid_public_notifier_properties` reports) and fails unless `dart analyze` reports it. Run it after changing the version. `flutter analyze` does not wait for the plugin and reports its warnings only some of the time.

**`json_serializable` note.** Nothing uses it yet. There are no `@JsonSerializable` classes and no `build.yaml`, and the `@JsonKey` annotations in `*.freezed.dart` come from `freezed_annotation`. It stays for future JSON boundaries such as backup/restore. Its `analyzer >=10.0.0 <15.0.0` range is wider than `freezed 4.0.3`'s `>=14.0.0`, so it does not limit analyzer upgrades today. If it becomes the binding constraint before anything uses it, drop it instead of holding the stack back.

**SQLite native library note.** `drift_flutter 0.3` uses `sqlite3 3.x`. That release bundles SQLite through Dart build hooks: at build time it downloads a hash-checked prebuilt library from the `sqlite3.dart` GitHub release. It replaces `sqlite3_flutter_libs`, which now resolves only as an empty `+eol` package. The database file is unchanged at `getApplicationDocumentsDirectory()/ledgerly.sqlite`. The exact `sqlite3` release, and therefore the SQLite version that ships, is pinned by the committed `pubspec.lock`; CI resolves with `flutter pub get --enforce-lockfile`.

### Android Build Toolchain

| Tool                          | Version  | Set in                                                  |
|-------------------------------|----------|---------------------------------------------------------|
| Gradle                        | `9.7.1`  | `android/gradle/wrapper/gradle-wrapper.properties`      |
| Android Gradle Plugin (AGP)   | `9.3.3`  | `android/settings.gradle.kts`                           |
| Kotlin Gradle Plugin (KGP)    | `2.4.21` | `android/settings.gradle.kts` (`apply false`)           |
| JDK                           | 17+      | CI uses Temurin 21 (`check.yml`, `android-release.yml`) |
| Java / Kotlin bytecode target | 17       | `android/app/build.gradle.kts`                          |

**Android toolchain pin note.** The Kotlin table (kotlinlang.org, "Configure a Gradle project") lists KGP 2.4.20–2.4.21 for Gradle 7.6.3–9.7.0 and AGP 8.5.2–9.3.1. Gradle 9.7.1 and AGP 9.3.3 are patch releases above those maxima (one Gradle patch, two AGP patches), and that is a deliberate choice. JetBrains does not list them as fully supported, and its page warns that newer versions may bring deprecation warnings or features that do not work. The patches stay on the same minor lines and fix release-build bugs: AGP 9.3.3 makes R8 output deterministic and fixes dex files that intermittently fail verification and crash the app on launch, and Gradle 9.7.1 fixes 9.7.0 regressions. Compared with 9.3.1 / 9.7.0, they add no new build warnings, and the release APKs keep the same manifests, `.so` and dex sizes, and R8 mapping. The AGP release notes require at least Gradle 9.5.0 for AGP 9.3. Flutter 3.50.3 fails the build below Gradle 9.3.1 or AGP 9.1.1 and on AGP 10 or later, and warns below Gradle 9.5.0 and AGP 9.3.1. It skips its KGP check (error below 2.4.10, warning below 2.4.20) under Built-in Kotlin. `flutter analyze --suggestions` flags this set by mistake: its table accepts AGP 9.3.x only with Gradle 9.5.0 and nothing newer, so it prints `Update Gradle to at least "9.5.0"` for Gradle 9.7.1 and still exits 0. AGP 9.4 and Gradle 9.8 also build, but they are above the Kotlin table's limits, so wait for a KGP release that lists them. `android.builtInKotlin=true` means AGP compiles Kotlin with the KGP on the build classpath, which is why the `apply false` line in `settings.gradle.kts` sets the compiler version. The Flutter 3.50.0 Gradle plugin no longer uses the legacy variant API, but `android.newDsl=false` stays because `android_file_picker` (up to 2.1.5, pulled in by `file_picker`) configures the legacy `LibraryExtension` and fails under the new DSL. When it is fixed, set the flag to `true` instead of deleting it, because Flutter's `DisableNewDslMigration` adds `android.newDsl=false` back to a `gradle.properties` that lacks it. See [`docs/architecture/dependencies.md`](docs/architecture/dependencies.md#android-build-toolchain).

### iOS Build Toolchain

| Item                | Value                  | Set in                                                                 |
|---------------------|------------------------|------------------------------------------------------------------------|
| Deployment target   | iOS `15.0`             | `IPHONEOS_DEPLOYMENT_TARGET` in `ios/Runner.xcodeproj/project.pbxproj` |
| Xcode               | 16+                    | GoogleSignIn-iOS 10.x `Package.swift` (`swift-tools-version: 6.0`)     |
| Plugin dependencies | Swift Package Manager  | Flutter-generated `FlutterGeneratedPluginSwiftPackage`                 |
| CocoaPods           | Not used               | No `ios/Podfile`                                                       |

**iOS toolchain note.** Flutter 3.50.0's migrators raise the deployment target from iOS 13.0 to 15.0, so iOS 13 and 14 devices cannot install new releases. Every iOS plugin ships a `Package.swift`, so the CocoaPods integration was removed as Flutter recommends. Adding a plugin without Swift Package Manager support brings CocoaPods back and fails the Podfile check in `ios-nightly.yml`. To accept that, commit the generated Podfile and the Pods `#include?` lines Flutter adds to `ios/Flutter/{Debug,Release}.xcconfig`, and remove the check. See [`docs/architecture/dependencies.md`](docs/architecture/dependencies.md#ios-build-toolchain).
