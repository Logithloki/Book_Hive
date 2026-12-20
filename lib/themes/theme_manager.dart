import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class ThemeManager extends ChangeNotifier {
  static const _burntOrange = Color(0xFFA5480E);
  static const _cream = Color(0xFFFFF8EC);
  static const _darkBackground = Color(0xFF20180F);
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
      seedColor: _burntOrange,
      brightness: brightness,
      primary: dark ? const Color(0xFFFFC468) : _burntOrange,
      onPrimary: dark ? const Color(0xFF3A2308) : const Color(0xFFFFFCF4),
      primaryContainer:
          dark ? const Color(0xFF593610) : const Color(0xFFFFE3AF),
      onPrimaryContainer:
          dark ? const Color(0xFFFFE5AE) : const Color(0xFF482805),
      secondary: dark ? const Color(0xFFE6C18A) : const Color(0xFF765627),
      onSecondary: dark ? const Color(0xFF38270E) : const Color(0xFFFFFCF4),
      tertiary: dark ? const Color(0xFFF5AE5F) : const Color(0xFF8E4E12),
      onTertiary: dark ? const Color(0xFF402502) : const Color(0xFFFFFCF4),
      surface: dark ? const Color(0xFF2A2015) : const Color(0xFFFFFDF8),
      onSurface: dark ? const Color(0xFFF6E9D7) : const Color(0xFF302315),
      onSurfaceVariant:
          dark ? const Color(0xFFD7C2A7) : const Color(0xFF6D5B47),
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
