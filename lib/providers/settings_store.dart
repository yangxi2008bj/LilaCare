import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore extends ChangeNotifier {
  static const _kTheme = 'lila_theme_mode';
  static const _kLocale = 'lila_locale';
  static const _kReminders = 'lila_reminders';

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('zh');
  bool _reminders = true;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get reminders => _reminders;

  bool get isZh => _locale.languageCode == 'zh';

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final tm = p.getString(_kTheme);
    if (tm == 'light') {
      _themeMode = ThemeMode.light;
    } else if (tm == 'dark') {
      _themeMode = ThemeMode.dark;
    }
    final loc = p.getString(_kLocale);
    if (loc == 'en') _locale = const Locale('en');
    _reminders = p.getBool(_kReminders) ?? true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _kTheme, mode == ThemeMode.light ? 'light' : mode == ThemeMode.dark ? 'dark' : 'system');
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kLocale, locale.languageCode);
  }

  Future<void> setReminders(bool on) async {
    _reminders = on;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kReminders, on);
  }
}
