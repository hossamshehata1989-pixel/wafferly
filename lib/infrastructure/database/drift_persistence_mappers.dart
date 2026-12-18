import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

import '../../core/money/money.dart';
import 'wafferly_database.dart';

/// Typed failure of the Drift persistence path, raised before any write.
final class DriftPersistenceException implements Exception {
  /// Stable machine-readable reason, e.g. `excess_minor_unit_precision`.
  final String reason;
  final String detail;

  const DriftPersistenceException(this.reason, [this.detail = '']);

  @override
  String toString() =>
      'DriftPersistenceException($reason)${detail.isEmpty ? '' : ': $detail'}';
}

/// Exact `Money` → minor units (Owner decision D8). Never routes through
/// `double`; excess fractional precision is rejected, never rounded.
final class MinorUnits {
  const MinorUnits._();

  /// Matches the `amount_minor` CHECK bound of the Phase 3 baseline.
  static final BigInt maxMagnitude = BigInt.parse('9000000000000000');

  static int fromMoney(Money amount, int minorUnitScale) {
    if (minorUnitScale < 0 || minorUnitScale > 3) {
      throw DriftPersistenceException(
        'invalid_minor_unit_scale',
        '$minorUnitScale',
      );
    }
    final scaled =
        amount.decimal * Decimal.parse('1${'0' * minorUnitScale}');
    if (!scaled.isInteger) {
      throw DriftPersistenceException(
        'excess_minor_unit_precision',
        'scale $minorUnitScale',
      );
    }
    final minor = scaled.toBigInt();
    if (minor <= BigInt.zero) {
      throw const DriftPersistenceException('non_positive_amount');
    }
    if (minor > maxMagnitude) {
      throw const DriftPersistenceException('amount_out_of_range');
    }
    return minor.toInt();
  }
}

/// Explicit `FinancialTransactionRecord.source` → `transactions.source_code`
/// mapping (Owner decision D8). Only sources the Drift path can produce are
/// listed; anything else is rejected rather than persisted as free text.
final class TransactionSourceCodes {
  const TransactionSourceCodes._();

  static const Map<String, String> _codes = {'manual': 'manual'};

  static String toCode(String source) =>
      _codes[source] ??
      (throw DriftPersistenceException('unsupported_source', source));
}

/// Symbolic Planner account for "the Book's Expense Ledger Account". The Drift
/// factory's Chart of Accounts maps every Expense category to it.
const String driftExpenseAccountSymbol = 'expense_account';

/// Explicit resolver from a Planner `EntryLine.accountId` to the Book/currency
/// `ledger_account_id` (Owner decision D7). No fuzzy or name-based lookup.
final class DriftLedgerAccountResolver {
  const DriftLedgerAccountResolver();

  /// Symbolic Planner accounts → system Chart Account id.
  static const Map<String, String> symbolicChartAccounts = {
    driftExpenseAccountSymbol: 'expense',
  };

  Future<String> resolve(
    WafferlyDatabase db, {
    required String bookId,
    required String currencyCode,
    required String accountId,
  }) async {
    final chartAccountId = symbolicChartAccounts[accountId];
    final rows = chartAccountId != null
        ? await db
              .customSelect(
                'SELECT ledger_account_id FROM ledger_accounts '
                'WHERE book_id = ? AND chart_account_id = ? '
                'AND currency_code = ? AND linked_account_id IS NULL',
                variables: [
                  Variable<String>(bookId),
                  Variable<String>(chartAccountId),
                  Variable<String>(currencyCode),
                ],
              )
              .get()
        : await db
              .customSelect(
                'SELECT ledger_account_id FROM accounts '
                'WHERE book_id = ? AND account_id = ? AND currency_code = ?',
                variables: [
                  Variable<String>(bookId),
                  Variable<String>(accountId),
                  Variable<String>(currencyCode),
                ],
              )
              .get();
    if (rows.length != 1) {
      throw DriftPersistenceException(
        'ledger_account_unresolved',
        '$accountId/$currencyCode',
      );
    }
    return rows.single.read<String>('ledger_account_id');
  }
}
