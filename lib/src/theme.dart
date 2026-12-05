import 'package:flutter/material.dart';

abstract final class MosaicColors {
  static const background = Color(0xFF080D13);
  static const surface = Color(0xFF111923);
  static const raised = Color(0xFF151F2B);
  static const border = Color(0xFF263747);
  static const cyan = Color(0xFF22D3EE);
  static const green = Color(0xFF10B981);
  static const muted = Color(0xFF82909E);
  static const text = Color(0xFFF1F5F9);
  static const amber = Color(0xFFFBBF24);
}

ThemeData buildMosaicTheme() {
  const scheme = ColorScheme.dark(
    primary: MosaicColors.cyan,
    secondary: MosaicColors.green,
    surface: MosaicColors.surface,
    error: Color(0xFFF87171),
    onPrimary: MosaicColors.background,
    onSecondary: MosaicColors.background,
    onSurface: MosaicColors.text,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: MosaicColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: MosaicColors.background,
      foregroundColor: MosaicColors.text,
      centerTitle: false,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF0D141C),
      hintStyle: const TextStyle(color: MosaicColors.muted),
      labelStyle: const TextStyle(color: MosaicColors.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MosaicColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MosaicColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MosaicColors.cyan, width: 1.4),
      ),
    ),
    cardTheme: CardThemeData(
      color: MosaicColors.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: MosaicColors.border),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
          color: MosaicColors.text,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5),
      titleLarge:
          TextStyle(color: MosaicColors.text, fontWeight: FontWeight.w700),
      titleMedium:
          TextStyle(color: MosaicColors.text, fontWeight: FontWeight.w700),
      bodyMedium: TextStyle(color: MosaicColors.text),
      bodySmall: TextStyle(color: MosaicColors.muted),
    ),
  );
}
