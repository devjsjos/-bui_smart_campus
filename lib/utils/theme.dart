import 'package:flutter/material.dart';

/// Système de design exclusif BUI Smart Campus
/// Palette : Bleu nuit universitaire + Ocre doré burundais + Blanc cassé
/// Typographie : sobre et académique
class BuiTheme {
  BuiTheme._();

  // ─── Palette ──────────────────────────────────────────────────────────────
  // Bleu nuit – couleur principale de l'institution
  static const Color navyDeep = Color(0xFF0D1B3E);
  static const Color navyMid = Color(0xFF1A2F5E);
  static const Color navyLight = Color(0xFF2A4480);

  // Ocre doré – accent chaud inspiré des tissus burundais (imvutano)
  static const Color goldDeep = Color(0xFFC8860A);
  static const Color goldMid = Color(0xFFE09A1B);
  static const Color goldLight = Color(0xFFF5C842);

  // Neutres
  static const Color parchment = Color(0xFFF7F4EE); // Fond principal (parchemin)
  static const Color paperWhite = Color(0xFFFFFFFF);
  static const Color inkGray = Color(0xFF4A4A5A);
  static const Color dustGray = Color(0xFF9898A8);
  static const Color lineGray = Color(0xFFE2E0DA);

  // Sémantiques
  static const Color success = Color(0xFF1E7A4A);
  static const Color danger = Color(0xFFC0392B);
  static const Color warning = Color(0xFFE67E22);
  static const Color info = Color(0xFF2471A3);

  // Dark mode
  static const Color darkBg = Color(0xFF0A0F1E);
  static const Color darkSurface = Color(0xFF131929);
  static const Color darkCard = Color(0xFF1C253A);
  static const Color darkBorder = Color(0xFF2A3550);

  // ─── ThemeData Light ──────────────────────────────────────────────────────
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: navyDeep,
      onPrimary: paperWhite,
      secondary: goldMid,
      onSecondary: navyDeep,
      surface: paperWhite,
      onSurface: navyDeep,
      error: danger,
    ),
    scaffoldBackgroundColor: parchment,
    cardColor: paperWhite,
    dividerColor: lineGray,

    appBarTheme: const AppBarTheme(
      backgroundColor: navyDeep,
      foregroundColor: paperWhite,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: paperWhite, fontSize: 18,
        fontWeight: FontWeight.w600, letterSpacing: 0.3,
      ),
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700,
        color: navyDeep, letterSpacing: -0.5),
      displayMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700,
        color: navyDeep, letterSpacing: -0.3),
      headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700,
        color: navyDeep),
      headlineMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600,
        color: navyDeep),
      headlineSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
        color: navyDeep),
      bodyLarge: TextStyle(fontSize: 15, color: inkGray, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, color: inkGray, height: 1.4),
      bodySmall: TextStyle(fontSize: 12, color: dustGray),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
        color: navyDeep, letterSpacing: 0.5),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: navyDeep,
        foregroundColor: paperWhite,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
          letterSpacing: 0.3),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: navyDeep,
        side: const BorderSide(color: navyDeep, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: paperWhite,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: lineGray),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: lineGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: navyMid, width: 2),
      ),
      labelStyle: const TextStyle(color: dustGray, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    cardTheme: CardThemeData(
      color: paperWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: lineGray, width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: parchment,
      labelStyle: const TextStyle(fontSize: 12, color: inkGray),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: const BorderSide(color: lineGray),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: paperWhite,
      selectedItemColor: navyDeep,
      unselectedItemColor: dustGray,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: goldMid,
      foregroundColor: navyDeep,
      elevation: 2,
    ),
  );

  // ─── ThemeData Dark ───────────────────────────────────────────────────────
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: goldMid,
      onPrimary: navyDeep,
      secondary: navyLight,
      onSecondary: paperWhite,
      surface: darkCard,
      onSurface: Color(0xFFE8E6E0),
      error: Color(0xFFE57373),
    ),
    scaffoldBackgroundColor: darkBg,
    cardColor: darkCard,
    dividerColor: darkBorder,

    appBarTheme: const AppBarTheme(
      backgroundColor: darkSurface,
      foregroundColor: Color(0xFFE8E6E0),
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Color(0xFFE8E6E0), fontSize: 18,
        fontWeight: FontWeight.w600, letterSpacing: 0.3,
      ),
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700,
        color: Color(0xFFE8E6E0), letterSpacing: -0.5),
      headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700,
        color: Color(0xFFE8E6E0)),
      headlineMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600,
        color: Color(0xFFE8E6E0)),
      headlineSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
        color: Color(0xFFE8E6E0)),
      bodyLarge: TextStyle(fontSize: 15, color: Color(0xFFB8B6C0), height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, color: Color(0xFFB8B6C0), height: 1.4),
      bodySmall: TextStyle(fontSize: 12, color: Color(0xFF7878A0)),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
        color: goldLight, letterSpacing: 0.5),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: goldMid,
        foregroundColor: navyDeep,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: goldMid, width: 2),
      ),
      labelStyle: const TextStyle(color: Color(0xFF7878A0), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    cardTheme: CardThemeData(
      color: darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: darkBorder, width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: goldMid,
      foregroundColor: navyDeep,
      elevation: 2,
    ),
  );
}
