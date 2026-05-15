import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../../features/budgets/data/models/budget_model.dart';
import '../../features/savings/data/models/savings_goal.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Use a fallback ID if testing without auth, so data still works
  String get _userId => _auth.currentUser?.uid ?? 'local_dev_user';

  // ─── Transactions ────────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _transactionsRef =>
      _db.collection('users').doc(_userId).collection('transactions');

  Stream<List<TransactionModel>> streamTransactions() {
    return _transactionsRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> saveTransaction(TransactionModel tx) async {
    await _transactionsRef.doc(tx.id).set(tx.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    await _transactionsRef.doc(id).delete();
  }

  // ─── Budgets ─────────────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _budgetsRef =>
      _db.collection('users').doc(_userId).collection('budgets');

  Stream<List<BudgetModel>> streamBudgets() {
    return _budgetsRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => BudgetModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> saveBudget(BudgetModel budget) async {
    await _budgetsRef.doc(budget.id).set(budget.toMap());
  }

  Future<void> deleteBudget(String id) async {
    await _budgetsRef.doc(id).delete();
  }

  // ─── Savings Goals ───────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _goalsRef =>
      _db.collection('users').doc(_userId).collection('savings_goals');

  Stream<List<SavingsGoal>> streamSavingsGoals() {
    return _goalsRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => SavingsGoal.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> saveSavingsGoal(SavingsGoal goal) async {
    await _goalsRef.doc(goal.id).set(goal.toMap());
  }

  Future<void> deleteSavingsGoal(String id) async {
    await _goalsRef.doc(id).delete();
  }
}
