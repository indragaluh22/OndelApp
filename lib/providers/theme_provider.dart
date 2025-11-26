import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  /// Getter boolean untuk Switch (true = Dark Mode)
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    _loadTheme();
  }

  /// =====================================================
  /// 🔹 Ambil tema dari SharedPreferences (di-load saat app dibuka)
  /// =====================================================
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDarkMode = prefs.getBool("isDarkMode") ?? false;

    _themeMode = savedDarkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  /// =====================================================
  /// 🔹 Toggle otomatis (Dark ↔ Light)
  /// =====================================================
  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();

    if (_themeMode == ThemeMode.dark) {
      _themeMode = ThemeMode.light;
      await prefs.setBool("isDarkMode", false);
    } else {
      _themeMode = ThemeMode.dark;
      await prefs.setBool("isDarkMode", true);
    }

    notifyListeners();
  }

  /// =====================================================
  /// 🔹 Set tema secara langsung
  ///     setTheme(true)  → Dark Mode
  ///     setTheme(false) → Light Mode
  /// =====================================================
  Future<void> setTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();

    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    await prefs.setBool("isDarkMode", isDark);

    notifyListeners();
  }

  /// =====================================================
  /// 🔹 Warna custom agar bisa dipakai global (opsional)
  /// =====================================================
  Color get primaryColor =>
      isDarkMode ? const Color(0xffb71c1c) : const Color(0xffe24f45);

  Color get background =>
      isDarkMode ? const Color(0xff121212) : Colors.grey.shade50;

  Color get cardColor => isDarkMode ? const Color(0xff1e1e1e) : Colors.white;

  Color get textColor => isDarkMode ? Colors.white70 : Colors.black87;
}
