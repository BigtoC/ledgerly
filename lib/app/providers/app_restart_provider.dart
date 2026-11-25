import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_restart_provider.g.dart';

/// Rebuilds the app on a fresh database and container. Overridden by
/// bootstrapFor; only a restore calls it.
@Riverpod(keepAlive: true, dependencies: [])
Future<void> Function() appRestart(Ref ref) => throw UnimplementedError(
  'appRestartProvider must be overridden by bootstrap()',
);
