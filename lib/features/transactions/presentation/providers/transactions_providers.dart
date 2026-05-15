import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/firestore_service.dart';
import '../../data/models/transaction_model.dart';

// ── Filter state ─────────────────────────────────────────────────────────────

class TransactionFilter {
  final String query;
  final TransactionType? type; // null = all
  final TransactionCategory? category; // null = all

  const TransactionFilter({
    this.query = '',
    this.type,
    this.category,
  });

  TransactionFilter copyWith({
    String? query,
    Object? type = _sentinel,
    Object? category = _sentinel,
  }) {
    return TransactionFilter(
      query: query ?? this.query,
      type: type == _sentinel ? this.type : type as TransactionType?,
      category: category == _sentinel
          ? this.category
          : category as TransactionCategory?,
    );
  }
}

const _sentinel = Object();

// ── Transactions StateNotifier ─────────────────────────────────────────────────

class TransactionsNotifier extends StateNotifier<List<TransactionModel>> {
  final FirestoreService _firestore;
  StreamSubscription? _sub;

  TransactionsNotifier(this._firestore) : super([]) {
    _init();
  }

  void _init() {
    _sub = _firestore.streamTransactions().listen((data) {
      state = data;
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> add(TransactionModel tx) async {
    // Optimistic update
    state = [tx, ...state];
    await _firestore.saveTransaction(tx);
  }

  Future<void> update(TransactionModel updated) async {
    state = [
      for (final tx in state)
        if (tx.id == updated.id) updated else tx,
    ];
    await _firestore.saveTransaction(updated);
  }

  Future<void> delete(String id) async {
    state = state.where((tx) => tx.id != id).toList();
    await _firestore.deleteTransaction(id);
  }
}

// ── Filter StateNotifier ───────────────────────────────────────────────────────

class FilterNotifier extends StateNotifier<TransactionFilter> {
  FilterNotifier() : super(const TransactionFilter());

  void setQuery(String q) => state = state.copyWith(query: q);

  void setType(TransactionType? t) =>
      state = state.copyWith(type: t ?? _sentinel);

  void setCategory(TransactionCategory? c) =>
      state = state.copyWith(category: c ?? _sentinel);

  void clear() => state = const TransactionFilter();
}

// ── Providers ─────────────────────────────────────────────────────────────────

/// All transactions (mutable)
final transactionsProvider =
    StateNotifierProvider<TransactionsNotifier, List<TransactionModel>>(
  (ref) {
    final firestore = ref.watch(firestoreServiceProvider);
    return TransactionsNotifier(firestore);
  },
);

/// Active filter
final transactionFilterProvider =
    StateNotifierProvider<FilterNotifier, TransactionFilter>(
  (ref) => FilterNotifier(),
);

/// Filtered + sorted transaction list
final filteredTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final all = ref.watch(transactionsProvider);
  final filter = ref.watch(transactionFilterProvider);

  var result = all.where((tx) {
    final matchQuery = filter.query.isEmpty ||
        tx.title.toLowerCase().contains(filter.query.toLowerCase()) ||
        (tx.note?.toLowerCase().contains(filter.query.toLowerCase()) ?? false);
    final matchType = filter.type == null || tx.type == filter.type;
    final matchCategory =
        filter.category == null || tx.category == filter.category;
    return matchQuery && matchType && matchCategory;
  }).toList();

  result.sort((a, b) => b.date.compareTo(a.date));
  return result;
});

/// Five most-recent transactions for the dashboard
final recentTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final all = ref.watch(transactionsProvider);
  final sorted = [...all]..sort((a, b) => b.date.compareTo(a.date));
  return sorted.take(5).toList();
});

/// Dashboard summary derived from the live transaction list
final dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  final all = ref.watch(transactionsProvider);
  final now = DateTime.now();

  // Only transactions in the current month
  final monthly = all.where(
      (tx) => tx.date.year == now.year && tx.date.month == now.month);

  final income =
      monthly.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
  final expenses =
      monthly.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);

  // Total balance = all time signed amounts
  final totalBalance = all.fold(0.0, (s, t) => s + t.signedAmount);

  return DashboardSummary(
    totalBalance: totalBalance,
    monthlyIncome: income,
    monthlyExpenses: expenses,
    monthlySavings: income - expenses,
  );
});

/// Weekly bar-chart data (last 7 days)
final weeklyBalancesProvider = Provider<List<DailyBalance>>((ref) {
  final all = ref.watch(transactionsProvider);
  final now = DateTime.now();

  return List.generate(7, (i) {
    final day = now.subtract(Duration(days: 6 - i));
    final dayTxs = all.where((t) =>
        t.date.year == day.year &&
        t.date.month == day.month &&
        t.date.day == day.day);
    final inc = dayTxs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
    final exp = dayTxs.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
    return DailyBalance(day: day, income: inc, expense: exp);
  });
});

/// Category totals for pie chart (expense only)
final categoryTotalsProvider =
    Provider<Map<TransactionCategory, double>>((ref) {
  final all = ref.watch(transactionsProvider);
  final Map<TransactionCategory, double> totals = {};
  for (final tx in all.where((t) => t.isExpense)) {
    totals[tx.category] = (totals[tx.category] ?? 0) + tx.amount;
  }
  return totals;
});

// ── Summary model ─────────────────────────────────────────────────────────────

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
