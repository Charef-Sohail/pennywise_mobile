import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

// ── Enums ─────────────────────────────────────────────────────────────────────

/// Whether money was received or spent
enum TransactionType { income, expense }

/// Built-in spending / earning categories
enum TransactionCategory {
  food,
  transport,
  shopping,
  entertainment,
  health,
  utilities,
  salary,
  freelance,
  investment,
  education,
  travel,
  other,
}

extension TransactionCategoryX on TransactionCategory {
  String get label => switch (this) {
        TransactionCategory.food => 'Food & Dining',
        TransactionCategory.transport => 'Transport',
        TransactionCategory.shopping => 'Shopping',
        TransactionCategory.entertainment => 'Entertainment',
        TransactionCategory.health => 'Health',
        TransactionCategory.utilities => 'Utilities',
        TransactionCategory.salary => 'Salary',
        TransactionCategory.freelance => 'Freelance',
        TransactionCategory.investment => 'Investment',
        TransactionCategory.education => 'Education',
        TransactionCategory.travel => 'Travel',
        TransactionCategory.other => 'Other',
      };

  IconData get icon => switch (this) {
        TransactionCategory.food => Icons.restaurant_rounded,
        TransactionCategory.transport => Icons.directions_car_rounded,
        TransactionCategory.shopping => Icons.shopping_bag_rounded,
        TransactionCategory.entertainment => Icons.movie_rounded,
        TransactionCategory.health => Icons.favorite_rounded,
        TransactionCategory.utilities => Icons.bolt_rounded,
        TransactionCategory.salary => Icons.work_rounded,
        TransactionCategory.freelance => Icons.laptop_rounded,
        TransactionCategory.investment => Icons.trending_up_rounded,
        TransactionCategory.education => Icons.school_rounded,
        TransactionCategory.travel => Icons.flight_rounded,
        TransactionCategory.other => Icons.category_rounded,
      };

  Color get color => switch (this) {
        TransactionCategory.food => const Color(0xFFFF6B6B),
        TransactionCategory.transport => const Color(0xFF4ECDC4),
        TransactionCategory.shopping => const Color(0xFFFFBE0B),
        TransactionCategory.entertainment => const Color(0xFF9B5DE5),
        TransactionCategory.health => const Color(0xFFFF006E),
        TransactionCategory.utilities => const Color(0xFF3A86FF),
        TransactionCategory.salary => const Color(0xFF06D6A0),
        TransactionCategory.freelance => const Color(0xFFFFB347),
        TransactionCategory.investment => const Color(0xFF5BC0BE),
        TransactionCategory.education => const Color(0xFF8338EC),
        TransactionCategory.travel => const Color(0xFFFB5607),
        TransactionCategory.other => const Color(0xFF8D99AE),
      };
}

// ── Model ─────────────────────────────────────────────────────────────────────

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
  final String? note;

  TransactionModel({
    String? id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
  }) : id = id ?? const Uuid().v4();

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome => type == TransactionType.income;
  double get signedAmount => isExpense ? -amount : amount;

  TransactionModel copyWith({
    String? title,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    DateTime? date,
    String? note,
    bool clearNote = false,
  }) {
    return TransactionModel(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: clearNote ? null : (note ?? this.note),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category.name,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map, String docId) {
    return TransactionModel(
      id: docId,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => TransactionType.expense,
      ),
      category: TransactionCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => TransactionCategory.other,
      ),
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
    );
  }
}

// ── Helper types ──────────────────────────────────────────────────────────────

class DailyBalance {
  final DateTime day;
  final double income;
  final double expense;
  const DailyBalance(
      {required this.day, required this.income, required this.expense});
}

