import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../transactions/data/models/transaction_model.dart';

/// A monthly spending budget for a specific category
class BudgetModel {
  final String id;
  final TransactionCategory category;
  final double limit; // monthly spending cap
  final String? note;

  BudgetModel({
    String? id,
    required this.category,
    required this.limit,
    this.note,
  }) : id = id ?? const Uuid().v4();

  BudgetModel copyWith({
    TransactionCategory? category,
    double? limit,
    String? note,
    bool clearNote = false,
  }) {
    return BudgetModel(
      id: id,
      category: category ?? this.category,
      limit: limit ?? this.limit,
      note: clearNote ? null : (note ?? this.note),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category': category.name,
      'limit': limit,
      'note': note,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map, String docId) {
    return BudgetModel(
      id: docId,
      category: TransactionCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => TransactionCategory.other,
      ),
      limit: (map['limit'] as num).toDouble(),
      note: map['note'] as String?,
    );
  }
}

/// Computed: budget + how much was spent this month
class BudgetStatus {
  final BudgetModel budget;
  final double spent;

  const BudgetStatus({required this.budget, required this.spent});

  double get remaining => budget.limit - spent;
  double get progress => (spent / budget.limit).clamp(0.0, 1.0);
  bool get isOverspent => spent > budget.limit;

  Color get statusColor {
    if (isOverspent) return const Color(0xFFFF6B6B);
    if (progress >= 0.8) return const Color(0xFFFFBE0B);
    return const Color(0xFF06D6A0);
  }
}
