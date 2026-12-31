import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeModeKey = 'themeMode';

  final Box? _settingsBox;
  ThemeMode _themeMode;

  ThemeProvider({Box? settingsBox})
      : _settingsBox = settingsBox ??
            (Hive.isBoxOpen('settings') ? Hive.box('settings') : null),
        _themeMode = ThemeMode.system {
    _loadThemeMode();
  }

  ThemeMode get themeMode => _themeMode;

  void _loadThemeMode() {
    final stored = _settingsBox?.get(_themeModeKey) as String?;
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
    _settingsBox?.put(_themeModeKey, mode.name);
    notifyListeners();
  }

  void toggleTheme(Brightness currentBrightness) {
    final isCurrentlyDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system && currentBrightness == Brightness.dark);
    setThemeMode(isCurrentlyDark ? ThemeMode.light : ThemeMode.dark);
  }
}
