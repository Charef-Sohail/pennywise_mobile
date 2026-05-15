import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// A savings goal the user wants to reach
class SavingsGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount; // how much contributed so far
  final DateTime targetDate;
  final Color color;
  final IconData icon;
  final String? note;

  SavingsGoal({
    String? id,
    required this.name,
    required this.targetAmount,
    this.savedAmount = 0,
    required this.targetDate,
    required this.color,
    required this.icon,
    this.note,
  }) : id = id ?? const Uuid().v4();

  double get progress =>
      (savedAmount / targetAmount).clamp(0.0, 1.0);

  bool get isCompleted => savedAmount >= targetAmount;

  double get remaining => (targetAmount - savedAmount).clamp(0, double.infinity);

  int get daysLeft => targetDate.difference(DateTime.now()).inDays;

  SavingsGoal copyWith({
    String? name,
    double? targetAmount,
    double? savedAmount,
    DateTime? targetDate,
    Color? color,
    IconData? icon,
    String? note,
    bool clearNote = false,
  }) {
    return SavingsGoal(
      id: id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      targetDate: targetDate ?? this.targetDate,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      note: clearNote ? null : (note ?? this.note),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'targetAmount': targetAmount,
      'savedAmount': savedAmount,
      'targetDate': targetDate.toIso8601String(),
      'color': color.value,
      'icon': icon.codePoint,
      'note': note,
    };
  }

  factory SavingsGoal.fromMap(Map<String, dynamic> map, String docId) {
    return SavingsGoal(
      id: docId,
      name: map['name'] as String,
      targetAmount: (map['targetAmount'] as num).toDouble(),
      savedAmount: (map['savedAmount'] as num?)?.toDouble() ?? 0.0,
      targetDate: DateTime.parse(map['targetDate'] as String),
      color: Color(map['color'] as int),
      icon: kGoalTemplates.firstWhere(
        (t) => t.icon.codePoint == (map['icon'] as int),
        orElse: () => kGoalTemplates.last,
      ).icon,
      note: map['note'] as String?,
    );
  }
}

// Preset goal templates (icon + color)
class GoalTemplate {
  final String name;
  final IconData icon;
  final Color color;
  const GoalTemplate(this.name, this.icon, this.color);
}

const kGoalTemplates = [
  GoalTemplate('Vacation', Icons.flight_rounded, Color(0xFFFB5607)),
  GoalTemplate('Car', Icons.directions_car_rounded, Color(0xFF3A86FF)),
  GoalTemplate('Home', Icons.home_rounded, Color(0xFF8338EC)),
  GoalTemplate('Emergency', Icons.health_and_safety_rounded, Color(0xFFFF006E)),
  GoalTemplate('Electronics', Icons.laptop_rounded, Color(0xFF4ECDC4)),
  GoalTemplate('Education', Icons.school_rounded, Color(0xFF06D6A0)),
  GoalTemplate('Wedding', Icons.favorite_rounded, Color(0xFFFF6B6B)),
  GoalTemplate('Business', Icons.business_center_rounded, Color(0xFFFFBE0B)),
  GoalTemplate('Other', Icons.savings_rounded, Color(0xFF8D99AE)),
];
