import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _kThemeMode = 'settings.themeMode';
  static const String _kLangCode = 'settings.langCode';
  ThemeMode _themeMode = ThemeMode.dark;
  String _languageCode = 'en';

  ThemeMode get themeMode => _themeMode;
  String get languageCode => _languageCode;

  Future<void> load() async {
    final SharedPreferences sp = await SharedPreferences.getInstance();
    final String? theme = sp.getString(_kThemeMode);
    final String? lang = sp.getString(_kLangCode);
    if (theme != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (ThemeMode m) => m.name == theme,
        orElse: () => ThemeMode.system,
      );
    }
    if (lang != null) _languageCode = lang;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final SharedPreferences sp = await SharedPreferences.getInstance();
    await sp.setString(_kThemeMode, mode.name);
  }

  Future<void> setLanguageCode(String code) async {
    _languageCode = code;
    notifyListeners();
    final SharedPreferences sp = await SharedPreferences.getInstance();
    await sp.setString(_kLangCode, code);
  }
}
