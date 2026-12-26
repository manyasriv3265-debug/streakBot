import 'package:flutter/material.dart';

class AppTheme {
  // Inspired by the Turning Big Goals Into Daily Success presentation palette
  static const Color forestEmerald = Color(0xFF0B6B46);
  static const Color brightEmerald = Color(0xFF1E8E5A);
  static const Color limeAccent = Color(0xFF88B834);
  static const Color softMintBg = Color(0xFFF1F9F4);
  static const Color softMintSurface = Color(0xFFE3F2E9);
  static const Color inkDark = Color(0xFF10241B);

  static const Color nightBg = Color(0xFF0A1410);
  static const Color nightCard = Color(0xFF12211A);
  static const Color nightElevated = Color(0xFF1A2F25);
  static const Color nightEmerald = Color(0xFF34D399);
  static const Color nightLime = Color(0xFFA3E635);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: forestEmerald,
      brightness: Brightness.light,
      primary: forestEmerald,
      secondary: limeAccent,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: softMintBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: softMintBg,
        foregroundColor: inkDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: forestEmerald.withValues(alpha: 0.10)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: softMintSurface,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? forestEmerald : Colors.black54,
          );
        }),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: forestEmerald,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: forestEmerald,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: softMintBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: nightEmerald,
      brightness: Brightness.dark,
      primary: nightEmerald,
      secondary: nightLime,
      surface: nightCard,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: nightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: nightBg,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: nightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: nightEmerald.withValues(alpha: 0.14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: nightCard,
        indicatorColor: nightElevated,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? nightEmerald : Colors.white60,
          );
        }),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: nightEmerald,
        foregroundColor: nightBg,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: nightCard,
        selectedColor: nightEmerald,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: nightElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
