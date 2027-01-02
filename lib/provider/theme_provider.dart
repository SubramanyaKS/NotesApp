import 'package:flutter/material.dart';
import 'package:notesapp/repositories/settings_repository.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeModeKey = 'themeMode';

  final SettingsRepository? _settingsRepository;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeProvider({SettingsRepository? settingsRepository})
      : _settingsRepository = settingsRepository {
    _loadThemeMode();
  }

  ThemeMode get themeMode => _themeMode;

  void _loadThemeMode() {
    final stored = _settingsRepository?.get<String>(_themeModeKey);
    if (stored == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (stored == 'light') {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.system;
    }
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _settingsRepository?.put(_themeModeKey, mode.name);
    notifyListeners();
  }

  void toggleTheme(Brightness currentBrightness) {
    final isCurrentlyDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system && currentBrightness == Brightness.dark);
    setThemeMode(isCurrentlyDark ? ThemeMode.light : ThemeMode.dark);
  }
}
