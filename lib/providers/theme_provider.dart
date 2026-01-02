import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constants.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeData _currentTheme = ThemeData.light();
  String _themeType = AppConstants.themeLight;

  ThemeProvider() {
    _loadTheme();
  }

  ThemeData get currentTheme => _currentTheme;
  String get themeType => _themeType;

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _themeType = prefs.getString(AppConstants.keyTheme) ?? AppConstants.themeLight;
    _applyTheme(_themeType);
  }

  Future<void> setTheme(String themeType) async {
    _themeType = themeType;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyTheme, themeType);
    _applyTheme(themeType);
    notifyListeners();
  }

  void _applyTheme(String themeType) {
    switch (themeType) {
      case AppConstants.themeDark:
        _currentTheme = ThemeData.dark().copyWith(
          primaryColor: Colors.blue,
          colorScheme: ColorScheme.dark(
            primary: Colors.blue,
            secondary: Colors.blueAccent,
          ),
        );
        break;
      case AppConstants.themeCustom:
        _currentTheme = ThemeData(
          primarySwatch: Colors.purple,
          primaryColor: Colors.purple,
          colorScheme: ColorScheme.light(
            primary: Colors.purple,
            secondary: Colors.purpleAccent,
          ),
        );
        break;
      default:
        _currentTheme = ThemeData.light().copyWith(
          primaryColor: Colors.blue,
          colorScheme: ColorScheme.light(
            primary: Colors.blue,
            secondary: Colors.blueAccent,
          ),
        );
    }
  }

  Future<void> setCustomTheme(Color primaryColor) async {
    _themeType = AppConstants.themeCustom;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyTheme, AppConstants.themeCustom);
    _currentTheme = ThemeData(
      primaryColor: primaryColor,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: primaryColor.withOpacity(0.7),
      ),
    );
    notifyListeners();
  }
}

