import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _themeKey = 'theme_mode';
const String _currencyKey = 'currency';

/// Theme and currency. Changing them updates the app and is saved.
class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  String _currency = '';

  ThemeMode get themeMode => _themeMode;

  /// Symbol or code shown before amounts. Empty = none.
  String get currency => _currency;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_themeKey);
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == savedTheme,
      orElse: () => ThemeMode.system,
    );
    _currency = prefs.getString(_currencyKey) ?? '';
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<void> setCurrency(String value) async {
    _currency = value.trim();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, _currency);
  }
}

/// One shared instance, so plain functions like formatMoney() can read it.
final SettingsProvider appSettings = SettingsProvider();
