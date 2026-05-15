import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

// ── Keys ──────────────────────────────────────────────────────────────────────

const _kThemeMode      = 'theme_mode';
const _kAccentColor    = 'accent_color';
const _kCurrency       = 'currency';
const _kCurrencySymbol = 'currency_symbol';
const _kUserName       = 'user_name';
const _kUserEmail      = 'user_email';
const _kAppLock        = 'app_lock_enabled';

// ── Settings model ────────────────────────────────────────────────────────────

class AppSettings {
  final int themeMode;
  final Color accentColor;
  final String currency;
  final String currencySymbol;
  final String userName;
  final String userEmail;
  final bool appLockEnabled;

  const AppSettings({
    this.themeMode = 0,
    this.accentColor = const Color(0xFF6200EE),
    this.currency = 'USD',
    this.currencySymbol = '\$',
    this.userName = 'John Doe',
    this.userEmail = 'john@example.com',
    this.appLockEnabled = false,
  });

  AppSettings copyWith({
    int? themeMode,
    Color? accentColor,
    String? currency,
    String? currencySymbol,
    String? userName,
    String? userEmail,
    bool? appLockEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      currency: currency ?? this.currency,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
    );
  }

  /// Convert themeMode int → Flutter ThemeMode
  ThemeMode get flutterThemeMode {
    switch (themeMode) {
      case 1: return ThemeMode.light;
      case 2: return ThemeMode.dark;
      // 3 = AMOLED — we treat this as dark at the ThemeMode level;
      // the AMOLED surface colors are applied via the theme builder in app.dart
      case 3: return ThemeMode.dark;
      default: return ThemeMode.system;
    }
  }

  bool get isAmoled => themeMode == 3;
}

// ── StateNotifier ─────────────────────────────────────────────────────────────

class SettingsNotifier extends StateNotifier<AppSettings> {
  final Box _box;

  SettingsNotifier(this._box)
      : super(AppSettings(
          themeMode: _box.get(_kThemeMode, defaultValue: 0) as int,
          accentColor: Color(
              _box.get(_kAccentColor, defaultValue: const Color(0xFF6200EE).value) as int),
          currency: _box.get(_kCurrency, defaultValue: 'USD') as String,
          currencySymbol:
              _box.get(_kCurrencySymbol, defaultValue: '\$') as String,
          userName: _box.get(_kUserName, defaultValue: 'John Doe') as String,
          userEmail: _box.get(_kUserEmail, defaultValue: 'john@example.com') as String,
          appLockEnabled:
              _box.get(_kAppLock, defaultValue: false) as bool,
        ));

  void setThemeMode(int mode) {
    _box.put(_kThemeMode, mode);
    state = state.copyWith(themeMode: mode);
  }

  void setAccentColor(Color color) {
    _box.put(_kAccentColor, color.value);
    state = state.copyWith(accentColor: color);
  }

  void setCurrency(String code, String symbol) {
    _box.put(_kCurrency, code);
    _box.put(_kCurrencySymbol, symbol);
    state = state.copyWith(currency: code, currencySymbol: symbol);
  }

  void setUserName(String name) {
    _box.put(_kUserName, name);
    state = state.copyWith(userName: name);
  }

  void setUserEmail(String email) {
    _box.put(_kUserEmail, email);
    state = state.copyWith(userEmail: email);
  }

  void setAppLock(bool enabled) {
    _box.put(_kAppLock, enabled);
    state = state.copyWith(appLockEnabled: enabled);
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final box = Hive.box('settings');
  return SettingsNotifier(box);
});

// ── Preset accent colors ──────────────────────────────────────────────────────

const kAccentColors = [
  Color(0xFF6200EE), // Purple (default)
  Color(0xFF3A86FF), // Blue
  Color(0xFF06D6A0), // Teal
  Color(0xFFFF6B6B), // Coral
  Color(0xFFFFBE0B), // Amber
  Color(0xFFFF006E), // Pink
  Color(0xFFFB5607), // Orange
  Color(0xFF8338EC), // Violet
  Color(0xFF219EBC), // Cyan
  Color(0xFF2DC653), // Green
];

// ── Currency options ──────────────────────────────────────────────────────────

class CurrencyOption {
  final String code;
  final String symbol;
  final String name;
  const CurrencyOption(this.code, this.symbol, this.name);
}

const kCurrencies = [
  CurrencyOption('USD', '\$', 'US Dollar'),
  CurrencyOption('EUR', '€', 'Euro'),
  CurrencyOption('GBP', '£', 'British Pound'),
  CurrencyOption('JPY', '¥', 'Japanese Yen'),
  CurrencyOption('CAD', 'CA\$', 'Canadian Dollar'),
  CurrencyOption('AUD', 'A\$', 'Australian Dollar'),
  CurrencyOption('CHF', 'Fr', 'Swiss Franc'),
  CurrencyOption('INR', '₹', 'Indian Rupee'),
  CurrencyOption('CNY', '¥', 'Chinese Yuan'),
  CurrencyOption('BRL', 'R\$', 'Brazilian Real'),
  CurrencyOption('MAD', 'DH', 'Moroccan Dirham'),
  CurrencyOption('DZD', 'DA', 'Algerian Dinar'),
  CurrencyOption('SAR', '﷼', 'Saudi Riyal'),
  CurrencyOption('AED', 'AED', 'UAE Dirham'),
  CurrencyOption('TRY', '₺', 'Turkish Lira'),
  CurrencyOption('MXN', 'MX\$', 'Mexican Peso'),
  CurrencyOption('SGD', 'S\$', 'Singapore Dollar'),
  CurrencyOption('KRW', '₩', 'South Korean Won'),
];
