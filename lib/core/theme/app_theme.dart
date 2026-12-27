import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// NHAP theme.
/// Fonts: Archivo (headings) and Source Sans 3 (body) — both bundled in
/// assets/fonts/ so they work offline.
/// Shapes: cards 18 radius, pill buttons 26 radius, inputs 16 radius.
abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      scaffoldBackgroundColor: AppColors.page,
      textTheme: _textTheme,
      cardTheme: _cardTheme,
      filledButtonTheme: _filledButtonTheme,
      outlinedButtonTheme: _outlinedButtonTheme,
      inputDecorationTheme: _inputDecorationTheme,
      navigationBarTheme: _navigationBarTheme,
      appBarTheme: _appBarTheme,
    );
    return base;
  }

  // ── Colour scheme ──────────────────────────────────────────────────────────
  static final _colorScheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.primary,
        onPrimary: AppColors.card,
        surface: AppColors.page,
        onSurface: AppColors.ink,
        error: AppColors.sos,
        onError: AppColors.card,
        surfaceContainerHighest: AppColors.card,
      );

  // ── Typography ─────────────────────────────────────────────────────────────
  // Archivo for display/headline/title; Source Sans 3 for body/label.
  static final _textTheme = const TextTheme(
    displayLarge: TextStyle(fontFamily: 'Archivo', fontWeight: FontWeight.w700),
    displayMedium: TextStyle(
      fontFamily: 'Archivo',
      fontWeight: FontWeight.w700,
    ),
    displaySmall: TextStyle(fontFamily: 'Archivo', fontWeight: FontWeight.w600),
    headlineLarge: TextStyle(
      fontFamily: 'Archivo',
      fontWeight: FontWeight.w700,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Archivo',
      fontWeight: FontWeight.w700,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'Archivo',
      fontWeight: FontWeight.w600,
    ),
    titleLarge: TextStyle(fontFamily: 'Archivo', fontWeight: FontWeight.w600),
    titleMedium: TextStyle(fontFamily: 'Archivo', fontWeight: FontWeight.w500),
    titleSmall: TextStyle(fontFamily: 'Archivo', fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontFamily: 'SourceSans3', fontSize: 16),
    bodyMedium: TextStyle(fontFamily: 'SourceSans3', fontSize: 16),
    bodySmall: TextStyle(fontFamily: 'SourceSans3', fontSize: 14),
    labelLarge: TextStyle(
      fontFamily: 'SourceSans3',
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(fontFamily: 'SourceSans3'),
    labelSmall: TextStyle(fontFamily: 'SourceSans3', fontSize: 12),
  ).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);

  // ── Cards: 18 radius, no border, no elevation ──────────────────────────────
  static final _cardTheme = CardThemeData(
    color: AppColors.card,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
  );

  // ── Filled (primary) buttons: pill shape (radius 26) ──────────────────────
  static final _filledButtonTheme = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.card,
      minimumSize: const Size(0, 48),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(
        fontFamily: 'SourceSans3',
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
    ),
  );

  // ── Outlined buttons: same pill, emerald border ────────────────────────────
  static final _outlinedButtonTheme = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      // White, because emerald text on the page colour is too faint to read.
      backgroundColor: AppColors.card,
      foregroundColor: AppColors.primary,
      minimumSize: const Size(0, 48),
      shape: const StadiumBorder(),
      side: const BorderSide(color: AppColors.primary),
      textStyle: const TextStyle(
        fontFamily: 'SourceSans3',
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
    ),
  );

  // ── Inputs: 16 radius ─────────────────────────────────────────────────────
  static final _inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: AppColors.card,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.inputOutline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.inputOutline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  // ── Bottom navigation bar ─────────────────────────────────────────────────
  static final _navigationBarTheme = NavigationBarThemeData(
    backgroundColor: AppColors.card,
    indicatorColor: AppColors.primaryTint,
    iconTheme: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: AppColors.primary);
      }
      return const IconThemeData(color: AppColors.secondary);
    }),
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      final selected = states.contains(WidgetState.selected);
      return TextStyle(
        fontFamily: 'SourceSans3',
        fontSize: 12,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        color: selected ? AppColors.primary : AppColors.secondary,
      );
    }),
    elevation: 2,
  );

  // ── App bar ───────────────────────────────────────────────────────────────
  static const _appBarTheme = AppBarTheme(
    backgroundColor: AppColors.card,
    foregroundColor: AppColors.ink,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontFamily: 'Archivo',
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    ),
  );
}
