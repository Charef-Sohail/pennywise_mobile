import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/transaction_model.dart';

// ── Summary state ─────────────────────────────────────────────────────────────

class DashboardSummary {
  final double totalBalance;
  final double monthlyIncome;
  final double monthlyExpenses;
  final double monthlySavings;

  const DashboardSummary({
    required this.totalBalance,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.monthlySavings,
  });
}

// ── Providers ─────────────────────────────────────────────────────────────────

/// All transactions (mock for now, later swap for Firestore repository)
final transactionsProvider = Provider<List<TransactionModel>>((ref) {
  return MockTransactions.data;
});

/// Dashboard summary computed from transaction list
final dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  return DashboardSummary(
    totalBalance:     MockTransactions.totalBalance,
    monthlyIncome:    MockTransactions.monthlyIncome,
    monthlyExpenses:  MockTransactions.monthlyExpenses,
    monthlySavings:   MockTransactions.monthlySavings,
  );
});

/// Recent transactions (first 5)
final recentTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final all = ref.watch(transactionsProvider);
  final sorted = [...all]..sort((a, b) => b.date.compareTo(a.date));
  return sorted.take(5).toList();
});

/// Weekly bar-chart data
final weeklyBalancesProvider = Provider<List<DailyBalance>>((ref) {
  return MockTransactions.weeklyBalances;
});

/// Pie-chart category totals
final categoryTotalsProvider = Provider<Map<TransactionCategory, double>>((ref) {
  return MockTransactions.categoryTotals;
});
