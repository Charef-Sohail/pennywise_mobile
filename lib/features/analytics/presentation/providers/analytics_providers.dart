import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';

// ── Period enum ───────────────────────────────────────────────────────────────

enum AnalyticsPeriod { week, month, year }

// ── Selected period provider ──────────────────────────────────────────────────

final analyticsPeriodProvider =
    StateProvider<AnalyticsPeriod>((ref) => AnalyticsPeriod.month);

// ── Filtered transactions for selected period ─────────────────────────────────

final periodTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final all = ref.watch(transactionsProvider);
  final period = ref.watch(analyticsPeriodProvider);
  final now = DateTime.now();

  return all.where((tx) {
    switch (period) {
      case AnalyticsPeriod.week:
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
        return tx.date.isAfter(start.subtract(const Duration(seconds: 1)));
      case AnalyticsPeriod.month:
        return tx.date.year == now.year && tx.date.month == now.month;
      case AnalyticsPeriod.year:
        return tx.date.year == now.year;
    }
  }).toList();
});

// ── Summary for selected period ───────────────────────────────────────────────

class AnalyticsSummary {
  final double income;
  final double expenses;
  final double savings;
  final double savingsRate; // percentage
  const AnalyticsSummary({
    required this.income,
    required this.expenses,
    required this.savings,
    required this.savingsRate,
  });
}

final analyticsSummaryProvider = Provider<AnalyticsSummary>((ref) {
  final txs = ref.watch(periodTransactionsProvider);
  final income = txs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
  final expenses = txs.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
  final savings = income - expenses;
  final savingsRate = income > 0 ? (savings / income * 100).clamp(0.0, 100.0) : 0.0;
  return AnalyticsSummary(
    income: income,
    expenses: expenses,
    savings: savings,
    savingsRate: savingsRate,
  );
});

// ── Category breakdown for period ─────────────────────────────────────────────

final periodCategoryTotalsProvider =
    Provider<Map<TransactionCategory, double>>((ref) {
  final txs = ref.watch(periodTransactionsProvider);
  final Map<TransactionCategory, double> totals = {};
  for (final tx in txs.where((t) => t.isExpense)) {
    totals[tx.category] = (totals[tx.category] ?? 0) + tx.amount;
  }
  // Sort by amount descending
  final sorted = Map.fromEntries(
    totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
  );
  return sorted;
});

// ── Monthly bar chart data (last 6 months) ────────────────────────────────────

class MonthlyData {
  final String label;
  final double income;
  final double expense;
  const MonthlyData(
      {required this.label, required this.income, required this.expense});
}

final monthlyTrendProvider = Provider<List<MonthlyData>>((ref) {
  final all = ref.watch(transactionsProvider);
  final now = DateTime.now();

  return List.generate(6, (i) {
    final monthOffset = 5 - i;
    final date = DateTime(now.year, now.month - monthOffset);
    final month = DateTime(date.year, date.month);
    final next = DateTime(date.year, date.month + 1);

    final monthTxs = all.where(
        (t) => t.date.isAfter(month.subtract(const Duration(seconds: 1))) &&
            t.date.isBefore(next));

    final income =
        monthTxs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
    final expense =
        monthTxs.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return MonthlyData(
      label: months[date.month - 1],
      income: income,
      expense: expense,
    );
  });
});

// ── Top spending categories (top 3) ───────────────────────────────────────────

class CategoryStat {
  final TransactionCategory category;
  final double amount;
  final double percentage;
  const CategoryStat(
      {required this.category,
      required this.amount,
      required this.percentage});
}

final topCategoriesProvider = Provider<List<CategoryStat>>((ref) {
  final totals = ref.watch(periodCategoryTotalsProvider);
  if (totals.isEmpty) return [];
  final total = totals.values.fold(0.0, (s, v) => s + v);
  return totals.entries
      .take(5)
      .map((e) => CategoryStat(
            category: e.key,
            amount: e.value,
            percentage: total > 0 ? e.value / total * 100 : 0,
          ))
      .toList();
});
