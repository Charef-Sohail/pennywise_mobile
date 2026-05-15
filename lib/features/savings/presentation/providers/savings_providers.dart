import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/firestore_service.dart';
import '../../data/models/savings_goal.dart';

// ── StateNotifier ─────────────────────────────────────────────────────────────

class SavingsGoalsNotifier extends StateNotifier<List<SavingsGoal>> {
  final FirestoreService _firestore;
  StreamSubscription? _sub;

  SavingsGoalsNotifier(this._firestore) : super([]) {
    _init();
  }

  void _init() {
    _sub = _firestore.streamSavingsGoals().listen((data) {
      state = data;
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> add(SavingsGoal goal) async {
    state = [...state, goal];
    await _firestore.saveSavingsGoal(goal);
  }

  Future<void> update(SavingsGoal updated) async {
    state = [for (final g in state) if (g.id == updated.id) updated else g];
    await _firestore.saveSavingsGoal(updated);
  }

  Future<void> delete(String id) async {
    state = state.where((g) => g.id != id).toList();
    await _firestore.deleteSavingsGoal(id);
  }

  /// Add a contribution to an existing goal
  Future<void> contribute(String id, double amount) async {
    SavingsGoal? updatedGoal;
    state = [
      for (final g in state)
        if (g.id == id)
          () {
            updatedGoal = g.copyWith(
                savedAmount: (g.savedAmount + amount).clamp(0, g.targetAmount));
            return updatedGoal!;
          }()
        else
          g,
    ];
    if (updatedGoal != null) {
      await _firestore.saveSavingsGoal(updatedGoal!);
    }
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

final savingsGoalsProvider =
    StateNotifierProvider<SavingsGoalsNotifier, List<SavingsGoal>>(
  (ref) {
    final firestore = ref.watch(firestoreServiceProvider);
    return SavingsGoalsNotifier(firestore);
  },
);

/// Overall savings summary
final savingsSummaryProvider =
    Provider<({double totalTarget, double totalSaved, int completed})>((ref) {
  final goals = ref.watch(savingsGoalsProvider);
  return (
    totalTarget: goals.fold(0.0, (s, g) => s + g.targetAmount),
    totalSaved: goals.fold(0.0, (s, g) => s + g.savedAmount),
    completed: goals.where((g) => g.isCompleted).length,
  );
});
