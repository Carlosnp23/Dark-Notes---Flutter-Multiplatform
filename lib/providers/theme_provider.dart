import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ThemeProvider handles dark/light mode and persists the setting using SharedPreferences
class ThemeProvider with ChangeNotifier {
  static const _key = 'isDark'; // Key used in SharedPreferences
  final SharedPreferences prefs;
  bool _isDark = true; // Current theme state, default is dark

  // Constructor: load saved theme from SharedPreferences
  ThemeProvider(this.prefs) {
    _isDark =
        prefs.getBool(_key) ?? true; // Default to dark if no preference saved
  }

  // Getter for current theme state
  bool get isDark => _isDark;

  // Getter for MaterialApp themeMode
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  // Toggle theme and save preference
  Future<void> toggle() async {
    _isDark = !_isDark; // Switch dark/light
    await prefs.setBool(_key, _isDark); // Persist preference
    notifyListeners(); // Notify UI to rebuild
  }
}
