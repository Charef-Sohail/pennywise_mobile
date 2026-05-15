import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/firestore_service.dart';
import '../../data/models/budget_model.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';

// ── Budgets StateNotifier ──────────────────────────────────────────────────────

class BudgetsNotifier extends StateNotifier<List<BudgetModel>> {
  final FirestoreService _firestore;
  StreamSubscription? _sub;

  BudgetsNotifier(this._firestore) : super([]) {
    _init();
  }

  void _init() {
    _sub = _firestore.streamBudgets().listen((data) {
      state = data;
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> add(BudgetModel budget) async {
    state = [...state, budget];
    await _firestore.saveBudget(budget);
  }

  Future<void> update(BudgetModel updated) async {
    state = [for (final b in state) if (b.id == updated.id) updated else b];
    await _firestore.saveBudget(updated);
  }

  Future<void> delete(String id) async {
    state = state.where((b) => b.id != id).toList();
    await _firestore.deleteBudget(id);
  }

  bool hasCategory(TransactionCategory category) =>
      state.any((b) => b.category == category);
}

// ── Providers ─────────────────────────────────────────────────────────────────

final budgetsProvider =
    StateNotifierProvider<BudgetsNotifier, List<BudgetModel>>(
  (ref) {
    final firestore = ref.watch(firestoreServiceProvider);
    return BudgetsNotifier(firestore);
  },
);

/// Budget statuses: each budget enriched with how much was actually spent
final budgetStatusesProvider = Provider<List<BudgetStatus>>((ref) {
  final budgets = ref.watch(budgetsProvider);
  final allTxs = ref.watch(transactionsProvider);
  final now = DateTime.now();

  // Only current-month expenses
  final monthlyExpenses = allTxs.where((tx) =>
      tx.isExpense &&
      tx.date.year == now.year &&
      tx.date.month == now.month);

  return budgets.map((budget) {
    final spent = monthlyExpenses
        .where((tx) => tx.category == budget.category)
        .fold(0.0, (s, tx) => s + tx.amount);
    return BudgetStatus(budget: budget, spent: spent);
  }).toList()
    ..sort((a, b) => b.progress.compareTo(a.progress)); // most at-risk first
});

/// Summary: total budgeted vs total spent this month
final budgetSummaryProvider =
    Provider<({double totalBudget, double totalSpent})>((ref) {
  final statuses = ref.watch(budgetStatusesProvider);
  return (
    totalBudget: statuses.fold(0.0, (s, b) => s + b.budget.limit),
    totalSpent: statuses.fold(0.0, (s, b) => s + b.spent),
  );
});
