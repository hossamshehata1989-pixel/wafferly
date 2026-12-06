// lib/services/budget_service.dart

import 'package:hive/hive.dart';
import '../models/budget.dart';
import '../models/transaction.dart';
import '../core/money/money.dart';
import 'transaction_query_service.dart';
import '../models/date_range.dart';
import '../models/enums/budget_period.dart';
import '../constants/transaction_constants.dart';
import '../features/analysis/registry/category_registry.dart';

/// Budget has no persisted currency field, so actual spending cannot safely be
/// compared with a budget limit. Keep actuals grouped by currency and let the
/// UI localize the explanation. An empty budget list is distinct from a budget
/// list whose current period has no matching spending.
final class BudgetSpendSummary {
  final bool hasBudgets;
  final Map<String, Money> excludedSpendByCurrency;

  BudgetSpendSummary({
    required this.hasBudgets,
    required Map<String, Money> excludedSpendByCurrency,
  }) : excludedSpendByCurrency = Map.unmodifiable(excludedSpendByCurrency);

  factory BudgetSpendSummary.noBudgets() =>
      BudgetSpendSummary(hasBudgets: false, excludedSpendByCurrency: const {});

  static BudgetSpendSummary fromTransactions(
    Iterable<Transaction> transactions,
  ) {
    final totals = <String, Money>{};
    for (final tx in transactions) {
      if (tx.type != TransactionType.expense &&
          tx.type != TransactionType.creditCardCharge) {
        continue;
      }
      totals.update(
        tx.currencyCode,
        (current) => current + Money.fromDouble(tx.amount),
        ifAbsent: () => Money.fromDouble(tx.amount),
      );
    }
    return BudgetSpendSummary(
      hasBudgets: true,
      excludedSpendByCurrency: totals,
    );
  }
}

class BudgetService {
  static const String _boxName = 'budgets';

  BudgetService({TransactionQueryService? transactionQueryService})
    : _transactionQueryService =
          transactionQueryService ?? const TransactionQueryService();

  final TransactionQueryService _transactionQueryService;

  Box<Budget> get _box => Hive.box<Budget>(_boxName);

  // ==========================================
  // 📥 CRUD Operations
  // ==========================================

  Future<void> createBudget(Budget budget) async {
    await _box.put(budget.id, budget);
  }

  Future<void> updateBudget(Budget budget) async {
    await _box.put(budget.id, budget);
  }

  Future<void> deleteBudget(String id) async {
    await _box.delete(id);
  }

  List<Budget> getAllBudgets() {
    return _box.values.toList();
  }

  List<Budget> getBudgetsByCategory(String categoryId) {
    return _box.values.where((b) => b.categoryId == categoryId).toList();
  }

  Budget? getBudgetById(String id) {
    return _box.get(id);
  }

  // ==========================================
  // 📊 Budget Calculations
  // ==========================================

  /// Reports actual spend by currency without comparing unlike currencies or
  /// inventing a currency for the current Budget model.
  BudgetSpendSummary getUnscopedSpendSummary(
    Iterable<Budget> budgets,
    DateTime referenceDate,
  ) {
    final budgetList = budgets.toList(growable: false);
    if (budgetList.isEmpty) return BudgetSpendSummary.noBudgets();

    final applicableTransactions = <Transaction>[];
    for (final tx in _transactionQueryService.getAllTransactions()) {
      if (tx.type != TransactionType.expense &&
          tx.type != TransactionType.creditCardCharge) {
        continue;
      }

      for (final budget in budgetList) {
        final range = getDateRangeForPeriod(budget.period, referenceDate);
        final endOfDay = DateTime(
          range.end.year,
          range.end.month,
          range.end.day,
          23,
          59,
          59,
          999,
        );
        if (tx.date.isBefore(range.start) || tx.date.isAfter(endOfDay)) {
          continue;
        }

        final subCategoryIds = CategoryRegistry.getSubCategories(
          budget.categoryId,
        ).map((category) => category.id).toSet();
        final matchesCategory =
            tx.categoryId == budget.categoryId ||
            (tx.subCategoryId != null &&
                subCategoryIds.contains(tx.subCategoryId));
        if (matchesCategory) {
          applicableTransactions.add(tx);
          break;
        }
      }
    }
    return BudgetSpendSummary.fromTransactions(applicableTransactions);
  }

  /// The former scalar API had no currency dimension. Fail explicitly instead
  /// of silently returning a sum across unlike currencies.
  @Deprecated(
    'Use getUnscopedSpendSummary until Budget has an approved currency.',
  )
  double getSpentAmount(String categoryId, DateTime start, DateTime end) {
    throw StateError(
      'Budget currency is undefined; cross-currency spend cannot be aggregated.',
    );
  }

  /// The former remaining-amount API cannot compare spend to a limit until
  /// Budget has an authoritative currency.
  @Deprecated(
    'Budget currency must be defined before computing remaining spend.',
  )
  double? getRemainingAmount(String categoryId, DateTime start, DateTime end) {
    // البحث عن الميزانية الخاصة بهذه الفئة
    Budget? budget;
    for (final b in _box.values) {
      if (b.categoryId == categoryId) {
        budget = b;
        break;
      }
    }

    // إذا لم توجد ميزانية، نرجع null
    if (budget == null) {
      return null;
    }
    throw StateError(
      'Budget currency is undefined; remaining spend cannot be compared with its limit.',
    );
  }

  /// الحصول على الميزانية الخاصة بفئة معينة (أول ميزانية تم العثور عليها)
  Budget? getBudgetForCategory(String categoryId) {
    for (final b in _box.values) {
      if (b.categoryId == categoryId) {
        return b;
      }
    }
    return null;
  }

  /// حساب نطاق التاريخ بناءً على نوع الفترة وتاريخ البداية
  DateRange getDateRangeForPeriod(BudgetPeriod period, DateTime referenceDate) {
    switch (period) {
      case BudgetPeriod.weekly:
        final weekStart = referenceDate.subtract(
          Duration(days: referenceDate.weekday - 1),
        );

        final start = DateTime(weekStart.year, weekStart.month, weekStart.day);

        final end = start.add(const Duration(days: 6));

        return DateRange(start: start, end: end);

      case BudgetPeriod.monthly:
        final start = DateTime(referenceDate.year, referenceDate.month, 1);
        final end = DateTime(referenceDate.year, referenceDate.month + 1, 0);
        return DateRange(start: start, end: end);

      case BudgetPeriod.yearly:
        final start = DateTime(referenceDate.year, 1, 1);
        final end = DateTime(referenceDate.year, 12, 31);
        return DateRange(start: start, end: end);
    }
  }

  /// حذف جميع الميزانيات (للاختبار)
  Future<void> deleteAllBudgets() async {
    await _box.clear();
  }

  /// عدد الميزانيات الكلي
  int get count => _box.length;
}
