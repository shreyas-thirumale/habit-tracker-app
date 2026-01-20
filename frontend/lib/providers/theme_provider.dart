import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark; // Always dark mode

  ThemeMode get themeMode => _themeMode;

  // Theme toggle disabled - dark mode only
  void toggleTheme(bool isDark) {
    // No-op: theme is always dark
  }
}
