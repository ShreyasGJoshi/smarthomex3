import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system; // Default to system theme
  static const String _themePreferenceKey = 'theme_preference';

  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadTheme();
  }

  /// Load the saved theme from device storage.
  void _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    // **FIXED**: Default to dark mode (index 2) if no preference is saved.
    final themeIndex = prefs.getInt(_themePreferenceKey) ?? 2;
    _themeMode = ThemeMode.values[themeIndex];
    notifyListeners();
  }

  /// Change and save the theme preference.
  Future<void> setTheme(ThemeMode themeMode) async {
    if (_themeMode == themeMode) return;

    _themeMode = themeMode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(_themePreferenceKey, themeMode.index);
  }
}
