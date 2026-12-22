import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'daos/account_dao.dart';
import 'daos/account_type_dao.dart';
import 'daos/category_dao.dart';
import 'daos/currency_dao.dart';
import 'daos/exchange_rate_dao.dart';
import 'daos/pending_transaction_dao.dart';
import 'daos/recurring_rule_dao.dart';
import 'daos/shopping_list_dao.dart';
import 'daos/transaction_dao.dart';
import 'daos/user_preferences_dao.dart';
import 'tables/account_types_table.dart';
import 'tables/accounts_table.dart';
import 'tables/categories_table.dart';
import 'tables/currencies_table.dart';
import 'tables/exchange_rates_table.dart';
import 'tables/pending_transactions_table.dart';
import 'tables/recurring_rules_table.dart';
import 'tables/shopping_list_items_table.dart';
import 'tables/transactions_table.dart';
import 'tables/user_preferences_table.dart';

part 'app_database.g.dart';

/// Root Drift database for Ledgerly.
///
/// Constructor takes a `QueryExecutor` so tests can inject
/// `NativeDatabase.memory()` and M4 bootstrap injects
/// `drift_flutter`'s `driftDatabase(name: 'ledgerly')`. Stream A
/// deliberately does **not** wire the production executor — that is
/// the M4 bootstrap's job.
///
/// MVP started at schema version 1. Adding `currencies.custom_name`
/// requires a real v1 -> v2 migration so existing databases pick up the
/// new nullable column without rewriting the historical v1 snapshot.
/// v3 introduced `shopping_list_items`. v4 introduces `recurring_rules`
/// and `pending_transactions` along with the partial UNIQUE index
/// `idx_pending_recurring_unique_partial` (added imperatively because
/// Drift cannot express the partial WHERE clause declaratively).
///
/// `beforeOpen` enables `PRAGMA foreign_keys = ON` so the
/// `.references(...)` constraints emitted by the MVP tables actually
/// fire at the SQLite engine level. SQLite defaults FKs off
/// per-connection; without this pragma, M3 repository tests for FK
/// integrity would silently pass.
@DriftDatabase(
  tables: [
    Currencies,
    Transactions,
    Categories,
    AccountTypes,
    Accounts,
    UserPreferences,
    ShoppingListItems,
    RecurringRules,
    PendingTransactions,
    ExchangeRates,
  ],
  daos: [
    CurrencyDao,
    TransactionDao,
    CategoryDao,
    AccountTypeDao,
    AccountDao,
    UserPreferencesDao,
    ShoppingListDao,
    RecurringRuleDao,
    PendingTransactionDao,
    ExchangeRateDao,
  ],
)
class AppDatabase(super.executor) extends _$AppDatabase {
  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _addRecurringPartialUniqueIndex();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(currencies, currencies.customName);
      }
      if (from < 3) {
        await m.createTable(shoppingListItems);
        await m.createIndex(shoppingListItemsAccountIdx);
        await m.createIndex(shoppingListItemsCategoryIdx);
      }
      if (from < 4) {
        // Create recurring_rules first — pending_transactions FK references it.
        await m.createTable(recurringRules);
        await m.createIndex(idxRecurringActiveDue);
        await m.createIndex(idxRecurringArchived);

        await m.createTable(pendingTransactions);
        await m.createIndex(idxPendingSource);
        await m.createIndex(idxPendingAccount);

        await _addRecurringPartialUniqueIndex();
      }
      if (from < 5) {
        await m.createTable(exchangeRates);
        await m.createIndex(idxExchangeRatesPair);
      }
      if (from < 6) {
        await m.addColumn(transactions, transactions.amountFormula);
      }
      if (from < 7) {
        await _backfillInvestmentCategory();
        await _retirePersonalCategory();
      }
      if (from < 8) {
        // SQLite cannot add a UNIQUE NOT NULL column without a constant
        // default, so the table is rebuilt with a fresh UUID per row.
        await m.alterTable(
          TableMigration(
            transactions,
            newColumns: [transactions.uuid],
            columnTransformer: {transactions.uuid: _sqlUuidV4},
          ),
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Data-only v7 step: appends the seeded `category.investment` expense
  /// row to installs whose first-run seed predates it. Placed after every
  /// existing row so user-chosen ordering is kept. Skipped when the row
  /// already exists (e.g. a user who archived it), keeping the step
  /// idempotent. Values mirror `_kSeededCategories` in `first_run_seed.dart`
  /// (icon `trending_up`, color index 9 = yellow80).
  Future<void> _backfillInvestmentCategory() {
    return customStatement(
      'INSERT INTO categories (l10n_key, icon, color, type, sort_order, '
      'is_archived) '
      "SELECT 'category.investment', 'trending_up', 9, 'expense', "
      '(SELECT COALESCE(MAX(sort_order) + 1, 0) FROM categories), 0 '
      'WHERE NOT EXISTS (SELECT 1 FROM categories '
      "WHERE l10n_key = 'category.investment')",
    );
  }

  /// Data-only v7 step: retires the seeded `category.personal` row. It is
  /// deleted when nothing references it; otherwise it is archived so the
  /// transactions, recurring rules, shopping-list drafts and pending rows
  /// that use it keep their history (archive-instead-of-delete).
  Future<void> _retirePersonalCategory() async {
    await customStatement(
      "DELETE FROM categories WHERE l10n_key = 'category.personal' "
      'AND NOT EXISTS (SELECT 1 FROM transactions '
      'WHERE category_id = categories.id) '
      'AND NOT EXISTS (SELECT 1 FROM recurring_rules '
      'WHERE category_id = categories.id) '
      'AND NOT EXISTS (SELECT 1 FROM shopping_list_items '
      'WHERE category_id = categories.id) '
      'AND NOT EXISTS (SELECT 1 FROM pending_transactions '
      'WHERE category_id = categories.id)',
    );
    await customStatement(
      'UPDATE categories SET is_archived = 1 '
      "WHERE l10n_key = 'category.personal'",
    );
  }

  /// A random lower-case v4 UUID per evaluated row, built in SQL for the
  /// v8 table rebuild: version nibble `4`, variant nibble one of `89ab`.
  static const CustomExpression<String> _sqlUuidV4 = CustomExpression(
    "lower(hex(randomblob(4)) || '-' || hex(randomblob(2)) || '-4' || "
    "substr(hex(randomblob(2)), 2) || '-' || "
    "substr('89ab', 1 + (abs(random()) % 4), 1) || "
    "substr(hex(randomblob(2)), 2) || '-' || hex(randomblob(6)))",
  );

  /// Partial UNIQUE index for recurring-source idempotency.
  /// Drift cannot express the partial WHERE clause declaratively, so we
  /// add it imperatively. Runs on both fresh installs (`onCreate`) and
  /// on v3→v4 upgrades.
  Future<void> _addRecurringPartialUniqueIndex() {
    return customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_pending_recurring_unique_partial '
      'ON pending_transactions(recurring_rule_id, date) '
      "WHERE source = 'recurring' AND recurring_rule_id IS NOT NULL",
    );
  }
}
