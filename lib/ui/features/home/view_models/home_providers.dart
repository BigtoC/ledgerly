// Home slice — co-located Riverpod providers (Wave 3 §2 inputs).
//
// Exposes lookup maps the screen needs to render rows + summary strip
// without importing the repository surfaces directly. Keeps screen
// imports compliant with the `widgets_forbid_data_internals` layer
// rule (only `app/providers/...` and feature-local files are
// reachable from the screen).
//
// Lookups are sourced from `watchAll(includeArchived: true)` so
// historical rows referencing archived categories / accounts still
// resolve to their metadata (Wave 3 §2 — "archived-safe lookups").

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import '../../../../app/providers/repository_providers.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/models/currency.dart';

/// `code → Currency` for `MoneyFormatter` lookups in the summary strip.
/// Includes tokens so any historical row whose `currency` was migrated
/// to a token still resolves; MVP creates only fiat transactions.
@Dependencies([currencyRepository])
final StreamProvider<Map<String, Currency>> homeCurrenciesByCodeProvider =
    StreamProvider.autoDispose((ref) {
      final repo = ref.watch(currencyRepositoryProvider);
      return repo
          .watchAll(includeTokens: true)
          .map((rows) => {for (final c in rows) c.code: c});
    }, dependencies: [currencyRepositoryProvider]);

/// `id → Category` lookup (active + archived) for transaction rows.
@Dependencies([categoryRepository])
final StreamProvider<Map<int, Category>> homeCategoriesByIdProvider =
    StreamProvider.autoDispose((ref) {
      final repo = ref.watch(categoryRepositoryProvider);
      return repo
          .watchAll(includeArchived: true)
          .map((rows) => {for (final c in rows) c.id: c});
    }, dependencies: [categoryRepositoryProvider]);

/// `id → Account` lookup (active + archived) for transaction rows.
@Dependencies([accountRepository])
final StreamProvider<Map<int, Account>> homeAccountsByIdProvider =
    StreamProvider.autoDispose((ref) {
      final repo = ref.watch(accountRepositoryProvider);
      return repo
          .watchAll(includeArchived: true)
          .map((rows) => {for (final a in rows) a.id: a});
    }, dependencies: [accountRepositoryProvider]);
