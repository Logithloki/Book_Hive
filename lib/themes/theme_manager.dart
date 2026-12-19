import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class ThemeManager extends ChangeNotifier {
  static const primary = Color(0xFF0D5C46);
  static const secondary = Color(0xFF16765D);
  static const accent = Color(0xFFE9A23B);
  static const paper = Color(0xFFFAF9F6);
  static const ink = Color(0xFF17231E);
  static const muted = Color(0xFF667085);
  static const darkBackground = Color(0xFF111916);
  static const cornerRadius = 16.0;
  static const displayFont = 'Playfair Display';

  static final ThemeData lightTheme = _buildTheme(Brightness.light);
  static final ThemeData darkTheme = _buildTheme(Brightness.dark);

  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;
  bool get followsSystem => _mode == ThemeMode.system;
  bool get isDarkMode => switch (_mode) {
        ThemeMode.dark => true,
        ThemeMode.light => false,
        ThemeMode.system =>
          SchedulerBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark,
      };
  ThemeData get currentTheme => isDarkMode ? darkTheme : lightTheme;

  void toggleTheme() {
    _mode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void useSystemTheme() {
    _mode = ThemeMode.system;
    notifyListeners();
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final background = dark ? darkBackground : paper;
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: dark ? const Color(0xFF91D6BA) : primary,
      onPrimary: dark ? const Color(0xFF102F23) : Colors.white,
      secondary: dark ? const Color(0xFF91D6BA) : secondary,
      onSecondary: dark ? const Color(0xFF102F23) : Colors.white,
      tertiary: dark ? accent : const Color(0xFF815200),
      surface: dark ? const Color(0xFF1B2620) : Colors.white,
      onSurface: dark ? const Color(0xFFF1F3EB) : ink,
      onSurfaceVariant: dark ? const Color(0xFFBBC9BE) : muted,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(cornerRadius),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Plus Jakarta Sans',
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      cardTheme:
          CardThemeData(color: scheme.surface, elevation: 0, shape: shape),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(cornerRadius)),
      ),
    );
  }
}
