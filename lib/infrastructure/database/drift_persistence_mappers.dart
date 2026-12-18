import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

import '../../core/money/money.dart';
import '../../financial_engine/planning/chart_of_accounts.dart';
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

  static const Map<String, String> _codes = {
    'manual': 'manual',
    // The Planner's Opening Balance source (Step 4b).
    'account_creation': 'account_creation',
  };

  static String toCode(String source) =>
      _codes[source] ??
      (throw DriftPersistenceException('unsupported_source', source));
}

/// Symbolic Planner account for "the Book's Expense Ledger Account". The Drift
/// factory's Chart of Accounts maps every Expense category to it.
const String driftExpenseAccountSymbol = 'expense_account';

/// Symbolic Planner account for "the Book's Opening Balance Equity Ledger
/// Account" (`ChartOfAccounts.openingBalanceEquityAccountId`; Step 4b).
const String driftOpeningBalanceEquitySymbol =
    ChartOfAccounts.openingBalanceEquityAccountId;

/// The exact system identity a symbolic Planner account must resolve to
/// (Step 4b R5): Chart Account id, class and normal side, `is_system = 1`.
final class DriftSystemChartAccount {
  final String chartAccountId;
  final String accountClass;
  final String normalSide;

  const DriftSystemChartAccount(
    this.chartAccountId,
    this.accountClass,
    this.normalSide,
  );
}

/// Explicit resolver from a Planner `EntryLine.accountId` to the Book/currency
/// `ledger_account_id` (Owner decision D7). No fuzzy or name-based lookup and
/// no auto-creation: a missing system Ledger Account is a typed failure
/// (provisioning is open item (h)).
final class DriftLedgerAccountResolver {
  const DriftLedgerAccountResolver();

  /// Symbolic Planner accounts → system Chart Account identity.
  static const Map<String, DriftSystemChartAccount> symbolicChartAccounts = {
    driftExpenseAccountSymbol: DriftSystemChartAccount(
      'expense',
      'expense',
      'debit',
    ),
    driftOpeningBalanceEquitySymbol: DriftSystemChartAccount(
      'opening_balance_equity',
      'equity',
      'credit',
    ),
  };

  Future<String> resolve(
    WafferlyDatabase db, {
    required String bookId,
    required String currencyCode,
    required String accountId,
  }) async {
    final system = symbolicChartAccounts[accountId];
    final rows = system != null
        ? await db
              .customSelect(
                'SELECT la.ledger_account_id FROM ledger_accounts la '
                'JOIN chart_accounts c '
                'ON c.chart_account_id = la.chart_account_id '
                'WHERE la.book_id = ? AND la.chart_account_id = ? '
                'AND la.currency_code = ? AND la.linked_account_id IS NULL '
                'AND la.linked_account_nature IS NULL AND c.is_system = 1 '
                'AND c.account_class = ? AND c.normal_side = ?',
                variables: [
                  Variable<String>(bookId),
                  Variable<String>(system.chartAccountId),
                  Variable<String>(currencyCode),
                  Variable<String>(system.accountClass),
                  Variable<String>(system.normalSide),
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
