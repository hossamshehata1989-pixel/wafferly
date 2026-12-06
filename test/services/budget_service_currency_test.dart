import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/models/transaction.dart';
import 'package:wafferly/services/budget_service.dart';

void main() {
  test('reports spend by currency without aggregating unlike currencies', () {
    final summary = BudgetSpendSummary.fromTransactions([
      Transaction(
        amount: 125.50,
        type: 'expense',
        date: DateTime(2026, 11, 6),
        currencyCode: 'EGP',
      ),
      Transaction(
        amount: 12.25,
        type: 'credit_card_charge',
        date: DateTime(2026, 11, 6),
        currencyCode: 'EGP',
      ),
      Transaction(
        amount: 7.75,
        type: 'expense',
        date: DateTime(2026, 11, 6),
        currencyCode: 'USD',
      ),
      Transaction(
        amount: 999,
        type: 'transfer',
        date: DateTime(2026, 11, 6),
        currencyCode: 'USD',
      ),
    ]);

    expect(summary.hasBudgets, isTrue);
    expect(summary.excludedSpendByCurrency.keys.toSet(), {'EGP', 'USD'});
    expect(summary.excludedSpendByCurrency['EGP'].toString(), '137.75');
    expect(summary.excludedSpendByCurrency['USD'].toString(), '7.75');
  });

  test('legacy scalar API fails explicitly until budget currency exists', () {
    final service = BudgetService();
    expect(
      () =>
          service.getSpentAmount('food', DateTime(2026), DateTime(2026, 1, 31)),
      throwsStateError,
    );
  });

  test('no budgets produces an empty non-warning summary', () {
    final service = BudgetService();
    final summary = service.getUnscopedSpendSummary(
      const [],
      DateTime(2026, 11, 6),
    );

    expect(summary.hasBudgets, isFalse);
    expect(summary.excludedSpendByCurrency, isEmpty);
  });

  test('budgets with no matching transactions remain distinguishable', () {
    final summary = BudgetSpendSummary.fromTransactions(const []);

    expect(summary.hasBudgets, isTrue);
    expect(summary.excludedSpendByCurrency, isEmpty);
  });
}
