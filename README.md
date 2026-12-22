# Ledgerly

Local-first Flutter expense tracker. Android-first, iOS supported. No bank
sync, no sign-in, no cloud required — data lives on the device; backup to
your own Google Drive is optional and off by default.

The authoritative spec is **[`PRD.md`](PRD.md)**. When this file and the
PRD disagree, the PRD wins. The milestone sequencing lives in
[`docs/plans/implementation-plan.md`](docs/plans/implementation-plan.md).

[![Check](https://github.com/BigtoC/ledgerly/actions/workflows/check.yml/badge.svg)](https://github.com/BigtoC/ledgerly/actions/workflows/check.yml)
[![Android release](https://github.com/BigtoC/ledgerly/actions/workflows/android-release.yml/badge.svg)](https://github.com/BigtoC/ledgerly/actions/workflows/android-release.yml)
[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/BigtoC/ledgerly)

## Status

**MVP complete.** All six feature slices (Splash, Home, Transactions,
Categories, Analysis, Settings) are on `main`, and several Phase 2 slices
have shipped on top of the MVP: recurring transactions + pending approval,
transaction search, extended multi-currency conversion with cached
exchange rates, charts (pie + daily bar with animations and interactive
selection), chart slice drill-down with per-slice item lists, Fortune
City CSV import and date-range CSV export from Settings, and a splash display-text redesign where
the start date renders inline with a rainbow gradient. The default
template is now `On {date} start using Ledgerly`, with multi-line
display-text input in Settings and an auto-prepend guarantee so the date
is always visible on the splash even if the user removes `{date}` from
their template.

Drift schema is at **v8** (v8 adds `transactions.uuid`; v7 backfills the
seeded Investment expense category and retires Personal;
`transactions.amount_formula` added in v6;
`exchange_rates` added in v5; `recurring_rules` + `pending_transactions`
added in v4). Snapshots are
committed under `drift_schemas/`.

## User handbook

### What Ledgerly is

Ledgerly is a private, local-first expense tracker for people who want fast
manual bookkeeping without bank sync, sign-in, or cloud setup. Data lives on
the device. Backup to your own Google Drive is optional and off by default:
Ledgerly asks you to sign in to Google only if you turn it on. The app is built
for quick daily logging: open it, record an expense or income in a few taps,
and review what happened today.

Ledgerly is a good fit if you want to:

- track personal spending manually
- separate money across multiple accounts
- log both expenses and income
- keep data on the device, with optional backup to your own Google Drive
- use a lightweight app instead of a finance platform

### Core ideas

- **Local-first:** data lives on the device. Backup to your own Google Drive
  is optional and off by default.
- **Fast entry:** categories, currencies, and a default cash account are seeded
  on first run so you can start immediately.
- **Simple structure:** transactions belong to an account, a category, and a
  currency.
- **Manual control:** nothing is imported automatically; you decide what gets
  recorded.

### First-time setup

On first launch, Ledgerly prepares the app with sensible defaults:

- a default account such as `Cash`
- seeded categories for common expense and income use cases
- a default currency based on the device locale
- your saved theme, language, and splash preferences when available

After setup, you can start recording transactions right away and adjust the
defaults later in `Settings`.

### Main screens

#### Splash screen and day counter

On launch, Ledgerly can show a standalone day counter before entering the main
app. This feature is independent of expense tracking: it counts the days since
a meaningful start date you choose, then displays the count in a sun-themed
visual layout.

- Use it to track a personal milestone, habit, relationship date, or any other
  date that matters to you.
- If the splash screen is enabled but no start date is set yet, Ledgerly asks
  you to choose one.
- A customizable display text appears below the day count. The default is
  `On {date} start using Ledgerly`, where `{date}` renders inline with a
  rainbow gradient (the day count number, the rainbow date, and the rest
  of the text share one block). You can also use `{days}` to embed the
  current day count in your text.
- The display text supports multiple lines — press return inside the
  Settings field to break across lines.
- If you delete `{date}` from your custom template, Ledgerly automatically
  shows the date in front of your text so the start date is never hidden.
- Tap the enter button on the splash screen to continue to `Home`.
- You can turn the splash screen off if you prefer opening directly to `Home`.

#### Home

`Home` is your day-by-day overview.

- See the currently selected day's transactions.
- Review quick summary information for that day.
- Move backward or forward between days.
- Start adding a new transaction from the main flow.
- A pending-approval section appears when recurring rules have generated
  entries for the selected day that wait for you to confirm or skip.
  `Settings > Pending transactions` lists them from every day.
- A search affordance lets you find historical transactions by memo,
  category, or amount across the full history.

#### Add / Edit Transaction

Use the transaction form to record money movement.

Typical flow:

1. Choose whether the entry is an expense or income.
2. Enter the amount.
3. Pick an account.
4. Pick a category.
5. Optionally add a memo.
6. Save the transaction.

You can also open an existing transaction to edit or delete it.

#### Analysis

`Analysis` visualizes how you spend.

- A pie chart breaks down expenses by category for the selected period.
- A daily bar chart shows day-over-day totals with smooth animations.
- Tap a pie slice or a legend row to drill into that category: the bar
  chart refilters and a per-slice list of matching transactions appears
  below the charts. Each row supports tap-to-edit and swipe-to-delete
  with a 4-second undo window.
- Multi-currency totals are converted using cached exchange rates; the
  app notifies you when it falls back to the last known rates older than
  about an hour.

#### Recurring transactions

`Settings > Recurring` lets you set up rules that pre-fill upcoming
transactions on a cadence (daily, weekly, monthly, etc.). Generated
entries land in the pending section on `Home`, and in
`Settings > Pending transactions`, for approval — nothing is written to
your books until you accept. Skipping an occurrence rejects
that single date with a 4-second undo window; the parent rule keeps
running.

#### Import from CSV

`Settings > Import from CSV` brings in transactions exported from the
Fortune City (記帳城市) app. Pick the CSV file and Ledgerly shows a
preview before anything is written:

- Accounts and categories are matched to existing ones by name, in any
  supported language. You choose where an unmatched account goes, and
  categories that don't exist yet are created (expense by default).
- 收入 (income) rows go to Salary when the note is 薪資, 薪资, 工资 or
  "Salary", and to Other income otherwise. Amounts are rounded half-up
  to two decimals, so `23.6000003814697` becomes 23.60.
- Each row keeps its original Recorded At time and appears on that day
  in Home, search and charts. A currency code that isn't in Ledgerly
  makes the row invalid.
- Rows that already exist are skipped, so importing the same file twice
  adds nothing. A duplicate is a row with the same Recorded At time,
  amount, currency and note. Re-importing a newer export of the same
  ledger therefore adds only the new rows. Ledgerly's own CSV export
  also carries each transaction's ID, so importing it again still
  recognises a row you edited after exporting, and keeps your edit.
  Invalid rows are listed by line number and skipped.
- There is no file size or row limit. Large files are parsed in the
  background, and the import writes rows in chunks so the screen stays
  responsive (see [CSV import performance](#csv-import-performance)).
- Import writes every transaction at once, or none if it fails. The file
  is read on the device only and never uploaded, and the temporary copy
  the system file picker makes is deleted after reading.

#### Shopping list

Quick-capture flow for groceries and errands. Add items as drafts in a
dedicated list, then convert each draft into a real transaction with the
amount and category locked in. Useful when you record purchases away
from the till and want to settle the books later.

#### Manage Accounts

Use `Settings > Manage Accounts` to organize where money is stored.

- Create additional accounts beyond the default cash account.
- Assign an account type and currency.
- Keep historical integrity: accounts that already have transactions are kept
  for record history instead of being casually removed.

#### Categories

Use `Categories` to control how spending and income are classified.

- Start with seeded categories.
- Add your own custom categories.
- Rename categories to match your preferences.
- Archive used categories instead of deleting history-backed records.

#### Settings

Use `Settings` to personalize the app.

- Change theme mode.
- Change app language.
- Choose the default currency.
- Choose the default account.
- Manage categories and accounts (with archive-instead-of-delete for
  history-backed records).
- Manage recurring transaction rules.
- Approve or skip every pending transaction in one list; a red dot marks
  the entry while any are waiting.
- Import transactions from a Fortune City CSV export.
- Optionally back up all your data to your own Google Drive, on a tap or
  automatically (daily or weekly, while the app is open), and restore it on
  this or another device. Backup is off until you connect a Google account.
  Ledgerly saves backups to Google Drive's `appDataFolder`, a special
  per-app folder that doesn't appear in the user's Drive file list.
- Enable or disable the splash screen.
- Configure the splash day counter start date, the multi-line display
  text template (using `{date}` and `{days}` placeholders), and the
  enter button label.

### Daily usage example

If you buy lunch with cash, a common flow looks like this:

1. Open Ledgerly.
2. Tap to add a transaction.
3. Enter the amount you spent.
4. Select your `Cash` account.
5. Choose a category such as food or dining.
6. Optionally type a memo like `Lunch`.
7. Save.

The entry then appears on `Home` for that day.

### What Ledgerly does not do today

Ledgerly intentionally stays focused. The shipped product does **not**
include:

- bank sync
- cloud sync (the optional backup to your own Google Drive is a one-way
  snapshot, not sync)
- budget planning
- crypto wallet sync (the `pending_transactions` table supports
  blockchain-source rows, but the sync flow and wallet management UI
  are not implemented)
- CSV export
- account transfers or credit-card payoff flows
- automatic categorization or AI memo suggestions

Charts, recurring transactions, multi-currency conversion, and Fortune
City CSV import, which were Phase 2 stretch goals, have now shipped. The
app stays fast, understandable, and centered on manual logging.

## Prerequisites

- Flutter 3.50.4+ (stable channel, Dart 3.14.4). `flutter --version` must run
  cleanly.
- For Android builds: JDK 17 or newer (CI uses Temurin 21) + Android SDK.
  The Gradle wrapper fetches Gradle 9.7.1; AGP 9.3.3 and Kotlin 2.4.21 are
  pinned in `android/settings.gradle.kts`. See
  [`docs/architecture/dependencies.md`](docs/architecture/dependencies.md#android-build-toolchain).
- For iOS builds: Xcode 16 or newer (GoogleSignIn-iOS needs it). CocoaPods is
  not needed: every iOS plugin comes in through Swift Package Manager, and
  `ios/` has no Podfile. The app targets iOS 15.0. See
  [`docs/architecture/dependencies.md`](docs/architecture/dependencies.md#ios-build-toolchain).

## Common commands

```bash
flutter pub get                                     # resolve packages
flutter run                                         # device/emulator
dart analyze --fatal-infos                          # analyzer + flutter_lints + riverpod_lint (what CI runs)
flutter test test/unit/architecture/                # enforce layer boundaries
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch --delete-conflicting-outputs
dart run drift_dev schema dump \
  lib/data/database/app_database.dart drift_schemas/
flutter test                                        # all tests
flutter test test/widget/smoke_test.dart            # single file
flutter test --name 'M0 smoke'                      # single group
dart format .
```

Regenerate code whenever a `@freezed`, `@riverpod`, or Drift
`@DriftDatabase` / `@DataClassName` annotation changes — the build fails
loudly if generated files are stale.

## Website

```bash
corepack enable
yarn --cwd site install
yarn --cwd site dev
yarn --cwd site test
yarn --cwd site check
yarn --cwd site build
```

GitHub Pages deploys from `.github/workflows/github-pages.yml`. The public APK
download button on the site resolves the latest GitHub Release at Astro build
time and falls back to the Releases page when release metadata is unavailable.

## Code wiki

The [GitHub wiki](https://github.com/BigtoC/ledgerly/wiki) is generated by
[OpenWiki](https://github.com/langchain-ai/openwiki). Its source lives on the
wiki's `openwiki-source` branch, not in this repository; `openwiki/` is a
gitignored clone of it. `.github/workflows/openwiki-update.yml` updates and
republishes it every Sunday at 22:00 UTC.

```bash
git clone -b openwiki-source https://github.com/BigtoC/ledgerly.wiki.git openwiki  # once
git -C openwiki pull                                # fetch the latest CI update
openwiki visualize                                  # graph + reader on 127.0.0.1:4321
openwiki visualize openwiki --export /tmp/openwiki-viz  # static copy, kept outside the repo
```

## Project layout

```text
lib/
  app/        # bootstrap, router, MaterialApp, providers
  core/       # non-widget helpers (money_formatter, icon_registry, color_palette, date_helpers, CSV codecs)
  data/       # database (tables, DAOs), seed, services, repositories
  domain/
    models/     # Freezed models
    use_cases/  # cross-repository work (recurring generation, CSV import/export)
  ui/
    core/       # theme + shared widgets (adaptive shell)
    features/   # each slice has view_models/ (controllers, state, providers) and views/ (screens, widgets)
      splash/         # sun-themed splash with day count + inline rainbow {date}
      home/           # day-at-a-time list with summary strip, search, pending section
      transactions/   # add/edit form with calculator keypad
      categories/     # category list + form sheet with icon/color pickers
      analysis/       # charts (summary, breakdown, trend, drill-down) + account filter + app-bar memo search
        charts/       # ChartsSection, period track, summary/breakdown/trend/transactions cards, account filter
        search/       # memo search results + category detail
      accounts/       # account list + form (currency/type pickers; opened from Settings)
      recurring/      # recurring-rule list/form; generates pending approvals on Home
      shopping_list/  # draft-capture list that converts items into transactions
      settings/       # language, theme, defaults, splash + recurring entry points, CSV import/export, about
l10n/         # Source ARB files (app_en, app_zh, app_zh_CN, app_zh_TW)
test/
  unit/       # services / repositories / controllers / utils
  widget/     # widget tests (organized by feature)
  integration/
  support/    # shared in-memory DB + ProviderContainer fixtures
drift_schemas/ # Committed schema snapshots per schemaVersion (v1 – v8)
assets/
  splash/     # Sun-themed splash background image (shipped)
```

Cross-repository orchestration lives in `lib/domain/use_cases/` (e.g.
`RecurringGenerationUseCase`). A use case may take `AppDatabase` to run
one `db.transaction` across repositories, but never touches a DAO, a
table or Drift directly.

## Architecture guardrails

Enforced combinations of lint + review + tests keep the layers honest. See
PRD → Architecture for the full table. Headlines:

- Only `data/repositories/*` write to Drift or `flutter_secure_storage`.
- Drift data classes stay inside repositories; they never escape into
  controllers or widgets.
- Controllers expose immutable Freezed state + typed commands. Widgets
  never call DAOs, never construct Drift `Insertable` rows, and never
  transform data inside `build()`.
- Money is stored as integer minor units end-to-end. `double` is only
  allowed inside `core/utils/money_formatter.dart`.

`analysis_options.yaml` wires `flutter_lints` and the `riverpod_lint`
analysis-server plugin. CI enforces both with `dart analyze --fatal-infos`,
which waits for the plugin; `flutter analyze` does not wait and reports
riverpod_lint warnings only some of the time. The layer-boundary rules
live in `import_analysis_options.yaml` at the repo root and are enforced
by `test/unit/architecture/layer_boundaries_test.dart`, which CI runs as
its own step. Violations that predate the check are listed in that
file's `baseline:`; anything new fails CI.

## CSV import performance

The Fortune City CSV import has no row or size cap. To keep large files
from freezing the UI, `CsvImportUseCase`
(`lib/domain/use_cases/csv_import_use_case.dart`) splits the work. The
commit is still one all-or-nothing `db.transaction`.

| Step                 | How it is split                                                                                                                                                                                                                                                                                  |
|----------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Parse and validate   | One `Isolate.run`, off the UI isolate. The currencies are read once and sent with the bytes.                                                                                                                                                                                                     |
| Duplicate signatures | `getImportSignatures` reads 2,000 rows per page, keyset-paged on `id` (a rowid range scan; no new index).                                                                                                                                                                                        |
| Duplicate check      | Both loops in `_withoutDuplicates` yield to the event loop every 5,000 rows (`_kDedupChunk`). It runs on load and again inside the commit.                                                                                                                                                       |
| Commit               | `insertImported` is called with 1,000 rows at a time (`_kInsertChunk`) inside the one transaction. Each call is a savepoint, so any failing chunk rolls back every chunk and every created account type, account and category. Drift sends one table-update notification after the outer commit. |

The file is still read into memory whole; on Android the system picker
does that anyway. A streaming parser, and moving the commit's sort into
a worker, wait for a profile-mode trace that shows the need.

### Benchmark (2026-10-30)

How it was measured:

- `flutter test` on a Mac, in the JIT/debug VM.
- The database was a file opened with `NativeDatabase.createInBackground`,
  which matches the app's background-isolate `driftDatabase()`.
- Each size used a freshly seeded database, after one 2,000-row warm-up
  run.

The synthetic Fortune City exports had:

- 6 accounts and 40 categories;
- 24 categories that had to be created;
- about 6% 收入 rows;
- 5 currencies;
- about 8% of memos quoted (with commas or escaped quotes) and 10% empty;
- Recorded At values from 2018-11 to 2026-10;
- amounts with float32 artefacts such as `23.6000003814697`.

Every row parsed and imported with no errors.

**Longest UI-isolate block** is the largest gap between ticks of a 1 ms
`Timer.periodic` running alongside each step. A gap over about 100 ms is
a visible freeze.

| Rows (file size)  | Load, before → after | Commit, before → after | Re-import all duplicates, before → after |
|-------------------|----------------------|------------------------|------------------------------------------|
| 10,000 (0.5 MB)   | 26 → 2 ms            | 45 → 5 ms              | 48 → 13 ms                               |
| 50,000 (2.6 MB)   | 111 → 5 ms           | 207 → 14 ms            | 264 → 42 ms                              |
| 100,000 (5.2 MB)  | 226 → 25 ms          | 356 → 25 ms            | 522 → 29 ms                              |
| 200,000 (10.4 MB) | 536 → 53 ms          | 693 → 56 ms            | 1,731 → 71 ms                            |

"Before" is the uncapped code with no chunking. Each pair of columns
below is the longest block on load and on commit of a grown export: N
rows already imported plus 1,000 new ones. The "dedup yields" columns
are the final code.

| Rows already imported | Load, no dedup yields | Commit, no dedup yields | Load, dedup yields | Commit, dedup yields |
|-----------------------|-----------------------|-------------------------|--------------------|----------------------|
| 10,000                | 12 ms                 | 13 ms                   | 13 ms              | 14 ms                |
| 50,000                | 15 ms                 | 27 ms                   | 14 ms              | 30 ms                |
| 100,000               | 46 ms                 | 38 ms                   | 45 ms              | 29 ms                |
| 200,000               | 98 ms                 | 78 ms                   | 79 ms              | 52 ms                |

**Wall time**, with the final code:

| Rows    | Load   | Commit   | Re-import all duplicates | Test-process RSS peak |
|---------|--------|----------|--------------------------|-----------------------|
| 10,000  | 31 ms  | 88 ms    | 94 ms                    | 313 MB                |
| 50,000  | 165 ms | 404 ms   | 590 ms                   | 368 MB                |
| 100,000 | 363 ms | 687 ms   | 997 ms                   | 491 MB                |
| 200,000 | 752 ms | 1,373 ms | 2,089 ms                 | 758 MB                |

- Every step scales linearly: about 4 µs per row to load, 7 µs to
  commit, and 0.1 µs to match accounts and categories.
- The RSS figures are for the test process, which holds two databases
  and several copies of the data. They come to roughly 2 KB resident per
  row while the bytes, decoded text, parsed rows and transactions are all
  alive.
- The figures are pessimistic. AOT release builds run the Dart-side
  loops several times faster, though a phone CPU is slower than the Mac.
- The import hasn't yet been profiled on a device with
  `flutter run --profile` and DevTools at 100k–200k rows.
- The benchmark harness isn't checked in.

`docs/architecture/data-model.md` still documents about 10,000
transactions as the app-wide rendering limit. One import can take a
ledger past it.

## Contributing

PRs must be green on `.github/workflows/check.yml` (analysis, lint,
codegen, tests, Android debug build). The iOS debug build in
`.github/workflows/ios-nightly.yml` runs on PRs that change `pubspec.yaml`,
`pubspec.lock` or `ios/`, and on demand. It is not scheduled. The website has its own
`.github/workflows/site-check.yml`; release artifacts ship through
`.github/workflows/android-release.yml`.

## Reference:
- Color codes: https://m3.material.io/styles/color/static/baseline#c9263303-f4ef-4a33-ad57-7d91dc736b6b
