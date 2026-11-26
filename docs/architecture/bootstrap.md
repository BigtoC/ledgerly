# Bootstrap & First-Run

> Authoritative source: [`PRD.md` → *Bootstrap Sequence*](../../PRD.md#bootstrap-sequence).

`lib/main.dart` awaits `bootstrap()`. `lib/app/bootstrap.dart` runs the ordered async init **before** `runApp`:

1. **Open DB** (Drift)
2. **Initialize locale** (`intl` date data)
3. **Read prefs** (theme, locale, splash preferences — eagerly)
4. **Seed if empty** — first-run seed (currencies, default categories, one `Cash` account, `default_currency` from device locale) runs only when the DB is empty
5. **Build `ProviderScope`** with `appDatabaseProvider` overridden (the provider is injected via override rather than constructed inside the provider)
6. `runApp`

After the first frame, `App` schedules `RecurringGenerationUseCase.execute()` from the first-frame callback; failures are swallowed so startup is not blocked. `lib/app/app.dart` also eagerly reads `exchangeRateRepositoryProvider` so its default-currency listener starts on first build. The same first-frame callback then calls `availableAppUpdateProvider.notifier.checkAfter(exchangeRateRepository.startupRefresh)`: once the startup FX refresh settles it makes one GitHub `releases/latest` GET per launch, and once more after an in-process restore restart, only on Android ABIs, without blocking the frame, and logs only the exception type on failure. After a successful check, `checkAfter` deletes stale files under `<cacheDir>/updates/`, keeping only the found release's verified APK; a failed check deletes nothing, because it cannot tell which downloaded APK is still current. The download and install happen only on a badge tap (`AppUpdateController`): dio downloads the APK in the foreground, `AppUpdateRepository` checks it against the release asset's SHA-256 `digest`, and the `ledgerly/apk_installer` MethodChannel copies it into a `PackageInstaller` session on a background thread and commits it (prompt-free on Android 12+, otherwise the system confirm dialog). A release without a digest, and every failure, falls back to opening the APK URL in the system browser.

Inside the open-DB step, `bootstrap()`'s `openDatabase` closure awaits `DatabaseFileService.applyStagedRestore()` (`lib/data/services/database_file_service.dart`). It must finish before `AppDatabase` is constructed, because `driftDatabase` starts to resolve the path at that point. If there is no `<documents>/ledgerly.sqlite.restore`, the call is one `exists` check. If a cloud backup restore staged that file, the call deletes any leftover `ledgerly.sqlite-journal` and renames the staged file over `ledgerly.sqlite`. The delete is necessary: SQLite would roll a hot journal from the old file back into the restored file on its first open and corrupt it. If the process stops before the rename, the next start does both steps again. The same service gives Drift the path through `DriftNativeOptions(databasePath:)`. The path is `<documents>/ledgerly.sqlite`, which is the default path of `drift_flutter`, so no data moves.

`bootstrapFor` runs the steps from the open-DB step to `runApp` in a local `start()`, so a restore can finish without a cold start. Each `ProviderScope` it launches overrides `appRestartProvider` (`lib/app/providers/app_restart_provider.dart`) with a restart that runs `runApp(SizedBox.shrink())`, awaits `endOfFrame`, closes that scope's `AppDatabase` and calls `start()` again. `start()` applies the staged file, opens a new `AppDatabase` (a closed Drift database cannot be reopened), reads the preferences again, skips the seed, because the restored file has `first_run_completed`, and launches a new `ProviderScope` with new one-shot overrides. The interim frame is necessary. If `runApp` received the new `ProviderScope` directly, Flutter would keep the old `ProviderScopeState`, which only updates the overrides of its container: the `splashGateSnapshotProvider` closure would stay bound to the old preferences repository, and the `keepAlive` controllers would keep their state. A new key alone does not help, because the top-level `_rootNavigatorKey` in `router.dart` would let the new `Navigator` take over the old one's route stack in the same frame. One frame of `SizedBox.shrink()` unmounts the old scope, and `ProviderScopeState.dispose` disposes its container. That cancels the Drift stream and splash-gate subscriptions, closes the shared `Dio` and disposes the `keepAlive` repositories and controllers before the database closes. The new `App`'s first frame then runs recurring generation, the startup FX refresh and the update check again.

## Splash redirect

Root route uses a `go_router` `redirect:` that reads `splash_enabled` from `user_preferences` — there is no splash route visited when it is disabled. `SplashGateSnapshot` in `lib/app/providers/splash_redirect_provider.dart` bridges the preference stream into the synchronous `redirect:`, so splash-disabled launches redirect straight to `/home` without constructing `SplashScreen`.

## Splash display text

The default template is `'On {date} start using Ledgerly'`. `lib/ui/features/splash/view_models/splash_controller.dart` enforces the "date is always shown" rule by prepending `'{date} '` to any non-empty custom template that lacks it. `lib/core/utils/date_helpers.dart` returns `List<SplashTextSegment>` from `applySplashTemplateSegments()` so `lib/ui/features/splash/views/splash_screen.dart` can render the `{date}` span with `SplashRainbowGradientText` **inline** instead of using a separate date widget.

## Route table

Routes are wired in `lib/app/router.dart`:

`/splash`, `/splash/preview`, `/home`, `/home/add`, `/home/edit/:id`, `/home/shopping-list`, `/home/shopping-list/new`, `/home/shopping-list/:itemId`, `/analysis`, `/analysis/search/:categoryId`, `/settings`, `/settings/about`, `/settings/categories`, `/settings/pending`, `/settings/recurring`, `/settings/recurring/new`, `/settings/recurring/:id`, `/settings/import`, `/settings/export`, `/settings/backup`, `/settings/manage-accounts/new`, `/settings/manage-accounts/:id`.

Tapping the version label at the bottom of `settings_screen.dart` opens `lib/ui/features/settings/views/about_screen.dart` at `/settings/about`.
