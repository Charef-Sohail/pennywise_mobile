import 'package:flutter/material.dart';

/// Transaction type: income or expense
enum TransactionType { income, expense }

/// Predefined categories with icon and color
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
  other,
}

extension TransactionCategoryExtension on TransactionCategory {
  String get label {
    switch (this) {
      case TransactionCategory.food:        return 'Food & Dining';
      case TransactionCategory.transport:   return 'Transport';
      case TransactionCategory.shopping:    return 'Shopping';
      case TransactionCategory.entertainment: return 'Entertainment';
      case TransactionCategory.health:      return 'Health';
      case TransactionCategory.utilities:   return 'Utilities';
      case TransactionCategory.salary:      return 'Salary';
      case TransactionCategory.freelance:   return 'Freelance';
      case TransactionCategory.investment:  return 'Investment';
      case TransactionCategory.other:       return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionCategory.food:        return Icons.restaurant_rounded;
      case TransactionCategory.transport:   return Icons.directions_car_rounded;
      case TransactionCategory.shopping:    return Icons.shopping_bag_rounded;
      case TransactionCategory.entertainment: return Icons.movie_rounded;
      case TransactionCategory.health:      return Icons.favorite_rounded;
      case TransactionCategory.utilities:   return Icons.bolt_rounded;
      case TransactionCategory.salary:      return Icons.work_rounded;
      case TransactionCategory.freelance:   return Icons.laptop_rounded;
      case TransactionCategory.investment:  return Icons.trending_up_rounded;
      case TransactionCategory.other:       return Icons.category_rounded;
    }
  }

  Color get color {
    switch (this) {
      case TransactionCategory.food:        return const Color(0xFFFF6B6B);
      case TransactionCategory.transport:   return const Color(0xFF4ECDC4);
      case TransactionCategory.shopping:    return const Color(0xFFFFBE0B);
      case TransactionCategory.entertainment: return const Color(0xFF9B5DE5);
      case TransactionCategory.health:      return const Color(0xFFFF006E);
      case TransactionCategory.utilities:   return const Color(0xFF3A86FF);
      case TransactionCategory.salary:      return const Color(0xFF06D6A0);
      case TransactionCategory.freelance:   return const Color(0xFFFFB347);
      case TransactionCategory.investment:  return const Color(0xFF5BC0BE);
      case TransactionCategory.other:       return const Color(0xFF8D99AE);
    }
  }
}

/// Core transaction model
class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
  final String? note;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
  });

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome  => type == TransactionType.income;

  /// Signed amount: negative for expense, positive for income
  double get signedAmount => isExpense ? -amount : amount;
}

/// Mock data for development / testing
class MockTransactions {
  static final List<TransactionModel> data = [
    TransactionModel(
      id: '1',
      title: 'Monthly Salary',
      amount: 4500.00,
      type: TransactionType.income,
      category: TransactionCategory.salary,
      date: DateTime.now().subtract(const Duration(days: 1)),
      note: 'June paycheck',
    ),
    TransactionModel(
      id: '2',
      title: 'Grocery Shopping',
      amount: 120.50,
      type: TransactionType.expense,
      category: TransactionCategory.food,
      date: DateTime.now().subtract(const Duration(hours: 3)),
      note: 'Weekly groceries',
    ),
    TransactionModel(
      id: '3',
      title: 'Netflix Subscription',
      amount: 15.99,
      type: TransactionType.expense,
      category: TransactionCategory.entertainment,
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
    TransactionModel(
      id: '4',
      title: 'Uber Ride',
      amount: 23.40,
      type: TransactionType.expense,
      category: TransactionCategory.transport,
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
    TransactionModel(
      id: '5',
      title: 'Freelance Project',
      amount: 850.00,
      type: TransactionType.income,
      category: TransactionCategory.freelance,
      date: DateTime.now().subtract(const Duration(days: 3)),
      note: 'Website redesign',
    ),
    TransactionModel(
      id: '6',
      title: 'Electric Bill',
      amount: 88.00,
      type: TransactionType.expense,
      category: TransactionCategory.utilities,
      date: DateTime.now().subtract(const Duration(days: 4)),
    ),
    TransactionModel(
      id: '7',
      title: 'Nike Shoes',
      amount: 149.99,
      type: TransactionType.expense,
      category: TransactionCategory.shopping,
      date: DateTime.now().subtract(const Duration(days: 5)),
    ),
    TransactionModel(
      id: '8',
      title: 'Gym Membership',
      amount: 45.00,
      type: TransactionType.expense,
      category: TransactionCategory.health,
      date: DateTime.now().subtract(const Duration(days: 6)),
    ),
    TransactionModel(
      id: '9',
      title: 'Stock Dividend',
      amount: 220.00,
      type: TransactionType.income,
      category: TransactionCategory.investment,
      date: DateTime.now().subtract(const Duration(days: 7)),
    ),
    TransactionModel(
      id: '10',
      title: 'Restaurant Dinner',
      amount: 67.80,
      type: TransactionType.expense,
      category: TransactionCategory.food,
      date: DateTime.now().subtract(const Duration(days: 8)),
    ),
  ];

  /// Returns per-category spending totals for the pie chart
  static Map<TransactionCategory, double> get categoryTotals {
    final Map<TransactionCategory, double> totals = {};
    for (final tx in data.where((t) => t.isExpense)) {
      totals[tx.category] = (totals[tx.category] ?? 0) + tx.amount;
    }
    return totals;
  }

  /// Returns the last 7 days net balance for the bar chart
  static List<DailyBalance> get weeklyBalances {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final dayTxs = data.where((t) =>
          t.date.year == day.year &&
          t.date.month == day.month &&
          t.date.day == day.day);
      final income  = dayTxs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
      final expense = dayTxs.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
      return DailyBalance(day: day, income: income, expense: expense);
    });
  }

  static double get totalBalance {
    return data.fold(0.0, (sum, t) => sum + t.signedAmount) + 8000; // base
  }

  static double get monthlyIncome {
    return data.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
  }

  static double get monthlyExpenses {
    return data.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
  }

  static double get monthlySavings => monthlyIncome - monthlyExpenses;
}

class DailyBalance {
  final DateTime day;
  final double income;
  final double expense;
  const DailyBalance({required this.day, required this.income, required this.expense});
}
