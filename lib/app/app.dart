import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import '../core/l10n/app_localizations_delegates.dart';
import '../l10n/app_localizations.dart';
import '../ui/core/theme/app_theme.dart';
import '../ui/features/settings/backup/view_models/backup_controller.dart';
import 'providers/app_update_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/repository_providers.dart';
import 'providers/theme_provider.dart';
import 'router.dart';

@Dependencies([
  router,
  themeMode,
  userLocalePreference,
  exchangeRateRepository,
  BackupController,
])
class const App({
  super.key,
  final VoidCallback? onFirstFrame,

  /// Bootstrap rolled a failed restore back, so the first frame says so.
  final bool restoreFailed = false,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final AppLifecycleListener _lifecycle;
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    // onShow: back from the background. Not onResume, which also fires for
    // the notification shade and the Connect account picker (D-17).
    _lifecycle = AppLifecycleListener(onShow: _backUpIfDue);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _runFirstFrameCallback(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _runFirstFrameCallback() {
    if (!mounted) return;
    widget.onFirstFrame?.call();
    if (widget.restoreFailed) {
      final l10n = AppLocalizations.of(_messenger.currentContext!);
      _messenger.currentState!.showSnackBar(
        SnackBar(content: Text(l10n.backupRestoreFailedSnackbar)),
      );
    }
    // Update check: after the first frame and the startup FX refresh, once
    // per launch.
    unawaited(
      ref
          .read(availableAppUpdateProvider.notifier)
          .checkAfter(ref.read(exchangeRateRepositoryProvider).startupRefresh),
    );
    _backUpIfDue();
  }

  /// The automatic backup, when one is due, after the startup FX refresh.
  /// The controller's working guard keeps it to one at a time.
  void _backUpIfDue() => unawaited(
    ref
        .read(backupControllerProvider.notifier)
        .backUpIfDue(
          after: ref.read(exchangeRateRepositoryProvider).startupRefresh,
        ),
  );

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final preferredLocale = ref.watch(userLocalePreferenceProvider);
    // Force instantiation of the keep-alive exchange-rate repository so
    // its DAO + defaultCurrency listeners register on first build.
    ref.watch(exchangeRateRepositoryProvider);
    return MaterialApp.router(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      locale: preferredLocale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (device, supported) => resolveChineseLocale(
        preferredLocale,
        supported,
        device ?? const Locale('en', 'US'),
      ),
      routerConfig: router,
      scaffoldMessengerKey: _messenger,
    );
  }
}
