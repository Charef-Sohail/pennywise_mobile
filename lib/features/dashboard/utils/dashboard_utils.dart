import 'package:intl/intl.dart';

class AppConfig {
  static String currencySymbol = '\$';
}

/// Formats a double as a currency string, e.g. $1,234.56
String formatCurrency(double amount, {String? symbol}) {
  final formatter = NumberFormat.currency(symbol: symbol ?? AppConfig.currencySymbol, decimalDigits: 2);
  return formatter.format(amount);
}

/// Returns a compact human-readable date, e.g. "Today", "Yesterday", "Jun 10"
String formatTransactionDate(DateTime date) {
  final now = DateTime.now();
  final today     = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final txDay     = DateTime(date.year, date.month, date.day);

  if (txDay == today)     return 'Today, ${DateFormat('HH:mm').format(date)}';
  if (txDay == yesterday) return 'Yesterday, ${DateFormat('HH:mm').format(date)}';
  return DateFormat('MMM d, HH:mm').format(date);
}

/// Returns abbreviated day name for bar chart, e.g. "Mon"
String shortDay(DateTime date) => DateFormat('EEE').format(date);
