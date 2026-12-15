// Settings screen (plan §3.1, §5).
//
// Layout: `CustomScrollView` with one `SliverToBoxAdapter` per section.
// Sections (order):
//   1. Appearance — theme segmented control + language selector.
//   2. General — default account, default currency, manage categories,
//      recurring.
//   3. Data Management — import from CSV, export data, Google Drive
//      backup (a subtitle while automatic backups are overdue), pending
//      transactions (red dot while any pending row awaits approval).
//   4. Splash — splash settings subsection (plan §6).
//
// The screen projects `settingsControllerProvider`, plus
// `pendingControllerProvider` for the pending dot, the backup frequency and
// last-backup providers for the backup subtitle, and the app version and
// update providers for the footer. It never reads repositories directly
// (PRD → Controller Contract).

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import '../../../../app/providers/app_update_provider.dart';
import '../../../../app/providers/app_version_provider.dart';
import '../../../../app/providers/default_currency_provider.dart';
import '../../../../app/providers/exchange_rates_provider.dart';
import '../../../../core/constants.dart';
import '../../../../domain/models/drive_backup.dart';
import '../../../../l10n/app_localizations.dart';
import '../../accounts/view_models/accounts_controller.dart';
import '../../home/view_models/pending_controller.dart';
import '../../home/view_models/pending_state.dart';
import '../backup/view_models/backup_providers.dart';
import '../view_models/settings_controller.dart';
import '../view_models/settings_state.dart';
import 'manage_accounts_tile.dart';
import 'default_currency_tile.dart';
import 'language_selector.dart';
import 'new_version_badge.dart';
import 'settings_section.dart';
import 'splash_settings_section.dart';
import 'theme_mode_selector.dart';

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
class const SettingsScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(settingsControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: switch (state) {
        AsyncData<SettingsState>(value: final SettingsData data) =>
          _SettingsBody(data: data),
        AsyncData<SettingsState>(value: SettingsError()) ||
        AsyncError() => const _ErrorSurface(),
        _ => const Center(child: CircularProgressIndicator()),
      },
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
class const _SettingsBody({required final SettingsData data})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final appVersion = ref.watch(appVersionProvider);
    final update = ref.watch(availableAppUpdateProvider);
    final hasPending = ref.watch(
      pendingControllerProvider.select(
        (s) => switch (s.value) {
          final PendingData d => d.items.any((i) => i.id != d.skippingId),
          _ => false,
        },
      ),
    );
    // D-26: only while automatic backup is on and this device's backups
    // have stalled. A loading or failed stream shows nothing, so a corrupt
    // preference row cannot break this screen.
    final backupPeriod = switch (ref.watch(backupFrequencyProvider)) {
      AsyncData(value: BackupFrequency.daily) => const Duration(days: 1),
      AsyncData(value: BackupFrequency.weekly) => const Duration(days: 7),
      _ => null,
    };
    final now = DateTime.now();
    final backupSubtitle = switch ((
      backupPeriod,
      ref.watch(backupLastBackupAtProvider),
    )) {
      (_?, AsyncData(value: null)) => l10n.backupNoBackupYet,
      (final period?, AsyncData(value: final last?))
          when now.difference(last) >= period * 2 =>
        l10n.backupTileOverdue(now.difference(last).inDays),
      _ => null,
    };
    const EdgeInsets cardPadding = EdgeInsets.symmetric(
      horizontal: homePageCardHorizontalPadding - 16,
    );
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: cardPadding,
          sliver: SliverToBoxAdapter(
            child: SettingsSection(
              title: l10n.settingsSectionAppearance,
              children: [
                ThemeModeSelector(value: data.themeMode),
                LanguageSelector(value: data.locale),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: cardPadding,
          sliver: SliverToBoxAdapter(
            child: SettingsSection(
              title: l10n.settingsSectionGeneral,
              children: [
                const ManageAccountsTile(),
                DefaultCurrencyTile(defaultCurrency: data.defaultCurrency),
                ListTile(
                  key: const ValueKey('settingsManageCategoriesTile'),
                  title: Text(l10n.settingsManageCategories),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/settings/categories'),
                ),
                ListTile(
                  key: const ValueKey('settingsRecurringTile'),
                  title: Text(l10n.settingsRecurringTile),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/recurring'),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: cardPadding,
          sliver: SliverToBoxAdapter(
            child: SettingsSection(
              title: l10n.settingsSectionDataManagement,
              children: [
                ListTile(
                  key: const ValueKey('settingsImportCsvTile'),
                  title: Text(l10n.settingsImportCsvTile),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/import'),
                ),
                ListTile(
                  key: const ValueKey('settingsExportDataTile'),
                  title: Text(l10n.settingsExportDataTile),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/export'),
                ),
                ListTile(
                  key: const ValueKey('settingsBackupTile'),
                  title: Text(l10n.settingsBackupTile),
                  subtitle: backupSubtitle == null
                      ? null
                      : Text(backupSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/backup'),
                ),
                ListTile(
                  key: const ValueKey('settingsPendingTransactionsTile'),
                  title: Text(l10n.settingsPendingTransactionsTile),
                  // The dot is visual only, so screen readers get a label.
                  trailing: Semantics(
                    label: hasPending
                        ? l10n.settingsPendingTransactionsDotSemantics
                        : null,
                    child: Badge(
                      key: const ValueKey('settingsPendingTransactionsDot'),
                      isLabelVisible: hasPending,
                      child: const Icon(Icons.chevron_right),
                    ),
                  ),
                  onTap: () => context.push('/settings/pending'),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: cardPadding,
          sliver: SliverToBoxAdapter(
            child: SplashSettingsSection(
              splashEnabled: data.splashEnabled,
              splashStartDate: data.splashStartDate,
              splashDisplayText: data.splashDisplayText,
              splashButtonLabel: data.splashButtonLabel,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 32),
            child: Center(
              // Wrap, not Row: the badge drops to its own line at 2x text
              // scale instead of overflowing.
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  GestureDetector(
                    onTap: () => context.push('/settings/about'),
                    child: Text(
                      appVersion
                              .whenData(
                                (info) =>
                                    'v${info.version}+${info.buildNumber}',
                              )
                              .value ??
                          '',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (update != null) NewVersionBadge(update: update),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorSurface extends StatelessWidget {
  const _ErrorSurface();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l10n.errorSnackbarGeneric),
      ),
    );
  }
}
