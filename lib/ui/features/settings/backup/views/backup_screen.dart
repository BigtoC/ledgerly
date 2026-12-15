// Settings → Google Drive backup
// (docs/superpowers/specs/2026-11-23-cloud-backup-design.md).
//
// Pure projection of `backupControllerProvider`, `backupAccountProvider`
// and `backupFrequencyProvider`: renders the not-connected, reconnect,
// load-failed and connected bodies and forwards taps; every state change
// happens in the controller. Back is blocked only while restoring.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import '../../../../../core/utils/date_helpers.dart';
import '../../../../../domain/models/drive_backup.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../csv_import/views/csv_import_preview_sections.dart';
import '../view_models/backup_controller.dart';
import '../view_models/backup_providers.dart';
import '../view_models/backup_state.dart';

@Dependencies([BackupController, backupAccount, backupFrequency])
class const BackupScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(backupControllerProvider);
    final busy = state is BackupWorking;
    return PopScope(
      canPop: switch (state) {
        BackupWorking(job: BackupJob.restore) => false,
        _ => true,
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.backupTitle)),
        body: switch ((state, ref.watch(backupAccountProvider))) {
          (BackupWorking(job: BackupJob.restore), _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.backupRestoring, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          // Also while it reloads, so the list stays after each command.
          (_, AsyncData(value: final account?)) => _ConnectedBody(
            account: account,
            state: state,
          ),
          // The first load, and the reload after Connect, Reconnect or Retry.
          (_, AsyncLoading() || AsyncValue(isLoading: true)) => const Center(
            child: CircularProgressIndicator(),
          ),
          (
            _,
            AsyncError(
              error: BackupException(failure: BackupFailure.notAuthorized),
            ),
          ) =>
            _NotConnectedBody(reconnect: true, state: state),
          (_, AsyncError()) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                l10n.backupLoadFailed,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              ?_failureLine(state, l10n),
              const SizedBox(height: 12),
              TextButton(
                onPressed: busy
                    ? null
                    : () => ref.invalidate(backupAccountProvider),
                child: Text(l10n.backupRetry),
              ),
              TextButton(
                onPressed: busy ? null : () => _disconnect(context, ref),
                child: Text(l10n.backupDisconnect),
              ),
            ],
          ),
          (_, AsyncData(value: null)) => _NotConnectedBody(
            reconnect: false,
            state: state,
          ),
        },
      ),
    );
  }
}

/// Not connected, or (with [reconnect]) connected but the account check
/// failed: no grant here, or another account's token (D-19).
@Dependencies([BackupController])
class const _NotConnectedBody({
  required final bool reconnect,
  required final BackupState state,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyLarge;
    final busy = state is BackupWorking;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        for (final line in [
          l10n.backupIntro,
          l10n.backupScopeNote,
          l10n.backupPrivacyNote,
          if (reconnect) l10n.backupReconnectNeeded,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(line, style: style),
          ),
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('backupConnectButton'),
          onPressed: busy ? null : () => _connect(context, ref),
          child: Text(reconnect ? l10n.backupReconnect : l10n.backupConnect),
        ),
        if (reconnect)
          TextButton(
            onPressed: busy ? null : () => _disconnect(context, ref),
            child: Text(l10n.backupDisconnect),
          ),
        ?_failureLine(state, l10n),
      ],
    );
  }
}

@Dependencies([BackupController, backupFrequency])
class const _ConnectedBody({
  required final BackupAccount account,
  required final BackupState state,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final controller = ref.read(backupControllerProvider.notifier);
    final frequency =
        ref.watch(backupFrequencyProvider).value ?? BackupFrequency.off;
    final busy = state is BackupWorking;
    final backingUp = state == const BackupState.working(BackupJob.backup);
    final mine = account.backups.where((b) => b.isThisDevice).firstOrNull;
    final message = switch (state) {
      BackupWorking(job: BackupJob.backup) => l10n.backupBackingUp,
      BackupFailed(:final failure) => _failureMessage(failure, l10n),
      _ => null,
    };
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.backupIntro, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 12),
                Text(l10n.backupPrivacyNote, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: CsvImportSectionHeader(title: l10n.backupSectionAccount),
        ),
        SliverToBoxAdapter(
          child: ListTile(
            key: const ValueKey('backupAccountTile'),
            title: Text(account.email),
            trailing: TextButton(
              onPressed: busy ? null : () => _disconnect(context, ref),
              child: Text(l10n.backupDisconnect),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: CsvImportSectionHeader(title: l10n.backupSectionAutomatic),
        ),
        SliverToBoxAdapter(
          child: RadioGroup<BackupFrequency>(
            groupValue: frequency,
            onChanged: (f) {
              if (f != null) unawaited(controller.setFrequency(f));
            },
            child: Column(
              children: [
                for (final (f, label) in [
                  (BackupFrequency.off, l10n.backupFrequencyOff),
                  (BackupFrequency.daily, l10n.backupFrequencyDaily),
                  (BackupFrequency.weekly, l10n.backupFrequencyWeekly),
                ])
                  RadioListTile<BackupFrequency>(
                    value: f,
                    enabled: !busy,
                    title: Text(label),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.backupAutomaticNote,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const ValueKey('backupNowButton'),
                  onPressed: busy ? null : controller.backUpNow,
                  child: backingUp
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.backupNow),
                ),
                const SizedBox(height: 12),
                Text(
                  mine == null
                      ? l10n.backupNoBackupYet
                      : l10n.backupLastBackup(
                          DateHelpers.formatDisplayDateTime(
                            mine.createdAt.toLocal(),
                            locale,
                          ),
                          _sizeMb(mine.sizeBytes),
                        ),
                ),
                if (message != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(message, style: theme.textTheme.bodyLarge),
                  ),
                if (state ==
                    const BackupState.failed(BackupFailure.notAuthorized))
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      key: const ValueKey('backupReconnectButton'),
                      onPressed: () => _connect(context, ref),
                      child: Text(l10n.backupReconnect),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: CsvImportSectionHeader(title: l10n.backupSectionList),
        ),
        if (account.backups.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(l10n.backupListEmpty),
            ),
          )
        else
          SliverList.builder(
            itemCount: account.backups.length,
            itemBuilder: (context, i) {
              final b = account.backups[i];
              return _BackupEntryTile(
                key: ValueKey('backupEntry:${b.id}'),
                backup: b,
                enabled: !busy,
              );
            },
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

@Dependencies([BackupController])
class const _BackupEntryTile({
  super.key,
  required final DriveBackup backup,
  required final bool enabled,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final b = backup;
    final date = DateHelpers.formatDisplayDateTime(
      b.createdAt.toLocal(),
      Localizations.localeOf(context).toString(),
    );
    final details =
        '${b.isThisDevice ? '${l10n.backupThisDevice} · ' : ''}'
        '${l10n.backupEntryDetails(_platformLabel(b.platform), b.appVersion, _sizeMb(b.sizeBytes))}';
    return ListTile(
      title: Text(date),
      subtitle: Text(
        b.restorable ? details : '$details\n${l10n.backupEntryNeedsUpdate}',
      ),
      trailing: PopupMenuButton<_EntryAction>(
        key: ValueKey('backupEntry:${b.id}:menu'),
        enabled: enabled,
        icon: const Icon(Icons.more_vert),
        onSelected: (action) async {
          final controller = ref.read(backupControllerProvider.notifier);
          // Taken before the dialog: a backup that finishes while it is
          // open re-lists the account, which can rebuild this row.
          final container = ProviderScope.containerOf(context, listen: false);
          final messenger = ScaffoldMessenger.of(context);
          final (title, body, label) = switch (action) {
            _EntryAction.restore => (
              l10n.backupRestoreConfirmTitle,
              l10n.backupRestoreConfirmBody(date),
              l10n.backupRestore,
            ),
            _EntryAction.delete => (
              l10n.backupDeleteConfirmTitle,
              l10n.backupDeleteConfirmBody(date),
              l10n.commonDelete,
            ),
          };
          final confirmed = await showConfirmDialog(
            context,
            title: title,
            body: body,
            confirmLabel: label,
            tonal: true,
          );
          if (!confirmed) return;
          await _runConfirmed(
            container,
            messenger,
            l10n,
            () => switch (action) {
              _EntryAction.restore => controller.restore(b),
              _EntryAction.delete => controller.delete(b),
            },
          );
        },
        itemBuilder: (_) => [
          if (b.restorable)
            PopupMenuItem(
              value: _EntryAction.restore,
              child: Text(l10n.backupRestore),
            ),
          PopupMenuItem(
            value: _EntryAction.delete,
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
  }
}

enum _EntryAction { restore, delete }

/// Connect or Reconnect, then the restore offer (D-25). Checks
/// `context.mounted` only before the dialog: the account reload that
/// connect() started usually replaces the body that owns [context] while
/// the dialog is open, and nothing after the dialog uses it.
@Dependencies([BackupController])
Future<void> _connect(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(backupControllerProvider.notifier);
  final offer = await controller.connect();
  if (offer == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.backupRestoreOfferTitle,
    body: l10n.backupRestoreOfferBody(
      DateHelpers.formatDisplayDateTime(offer.createdAt.toLocal(), locale),
      _platformLabel(offer.platform),
      offer.appVersion,
    ),
    confirmLabel: l10n.backupRestore,
  );
  if (confirmed) {
    await _runConfirmed(
      container,
      messenger,
      l10n,
      () => controller.restore(offer),
    );
  }
}

@Dependencies([BackupController])
Future<void> _disconnect(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(backupControllerProvider.notifier);
  final l10n = AppLocalizations.of(context);
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.backupDisconnectConfirmTitle,
    body: l10n.backupDisconnectConfirmBody,
    confirmLabel: l10n.backupDisconnect,
  );
  if (confirmed && context.mounted) {
    await _runConfirmed(
      ProviderScope.containerOf(context, listen: false),
      ScaffoldMessenger.of(context),
      l10n,
      controller.disconnect,
    );
  }
}

/// Runs a confirmed [command], unless an automatic backup started while
/// the dialog was open: the controller would ignore the command, so this
/// says so instead. Reads the state through [container], captured before
/// the dialog, because the widget may be gone by now: the restore offer's
/// body is usually replaced while its dialog is open. Waiting for the backup would be worse: a Restore
/// queued behind it could restart the app after the user left the screen,
/// and the backup prunes this device's older files, which a queued Restore
/// or Delete may name.
@Dependencies([BackupController])
Future<void> _runConfirmed(
  ProviderContainer container,
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  Future<void> Function() command,
) async {
  if (container.read(backupControllerProvider) is! BackupWorking) {
    return command();
  }
  messenger.showSnackBar(SnackBar(content: Text(l10n.backupBusy)));
}

/// The failure under the not-connected, reconnect and load-failed bodies.
/// Leaves out notAuthorized: those bodies already offer Connect or
/// Reconnect.
Widget? _failureLine(BackupState state, AppLocalizations l10n) =>
    switch (state) {
      BackupFailed(:final failure)
          when failure != BackupFailure.notAuthorized =>
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(_failureMessage(failure, l10n)),
        ),
      _ => null,
    };

String _failureMessage(BackupFailure f, AppLocalizations l10n) => switch (f) {
  BackupFailure.noNetwork => l10n.backupFailedNoNetwork,
  BackupFailure.storageFull => l10n.backupFailedStorageFull,
  BackupFailure.notAuthorized => l10n.backupReconnectNeeded,
  BackupFailure.newerSchema => l10n.backupFailedNewerSchema,
  BackupFailure.corrupt => l10n.backupFailedCorrupt,
  BackupFailure.unknown => l10n.errorSnackbarGeneric,
};

/// `Android` or `iOS`: proper nouns, not localized.
String _platformLabel(String platform) => platform == 'ios' ? 'iOS' : 'Android';

String _sizeMb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);
