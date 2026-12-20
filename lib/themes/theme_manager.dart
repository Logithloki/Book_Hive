import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class ThemeManager extends ChangeNotifier {
  static const _plum = Color(0xFF633D58);
  static const _cream = Color(0xFFFBF7F1);
  static const _darkBackground = Color(0xFF1B151B);
  static const _interfaceFont = 'IBM Plex Sans';
  static const _displayFont = 'Source Serif 4';
  static const cornerRadius = 16.0;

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
    final background = dark ? _darkBackground : _cream;
    final scheme = ColorScheme.fromSeed(
      seedColor: _plum,
      brightness: brightness,
      primary: dark ? const Color(0xFFE9BEDB) : _plum,
      onPrimary: dark ? const Color(0xFF372033) : const Color(0xFFFFF8FC),
      primaryContainer:
          dark ? const Color(0xFF4C3247) : const Color(0xFFF1E2ED),
      onPrimaryContainer:
          dark ? const Color(0xFFF5DDF0) : const Color(0xFF40263A),
      secondary: dark ? const Color(0xFFE5B9BD) : const Color(0xFF80535C),
      onSecondary: dark ? const Color(0xFF44282F) : const Color(0xFFFFF8F7),
      tertiary: dark ? const Color(0xFFE9B786) : const Color(0xFF805028),
      onTertiary: dark ? const Color(0xFF422B1A) : const Color(0xFFFFF8F1),
      surface: dark ? const Color(0xFF251D24) : const Color(0xFFFFFCF8),
      onSurface: dark ? const Color(0xFFF2E9F0) : const Color(0xFF2D232B),
      onSurfaceVariant:
          dark ? const Color(0xFFCDBEC8) : const Color(0xFF685C65),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(cornerRadius),
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: _interfaceFont,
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
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: shape,
          textStyle: const TextStyle(
            fontFamily: _interfaceFont,
            fontWeight: FontWeight.w600,
          ),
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

    TextStyle? editorial(TextStyle? base) => base?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.35,
        );

    final type = theme.textTheme;
    return theme.copyWith(
      textTheme: type.copyWith(
        displaySmall: editorial(type.displaySmall),
        headlineMedium: editorial(type.headlineMedium),
        headlineSmall: editorial(type.headlineSmall),
      ),
    );
  }
}
