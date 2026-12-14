import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  AppTheme._();

  // ─── Shapes ──────────────────────────────────────────────
  static const BorderRadius sm = BorderRadius.all(Radius.circular(4));
  static const BorderRadius xsm = BorderRadius.all(Radius.circular(8));
  static const BorderRadius md = BorderRadius.all(Radius.circular(12));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(16));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(24));
  static const BorderRadius full = BorderRadius.all(Radius.circular(9999));

  // ─── Elevation levels (tonal) ────────────────────────────
  // Tonal elevation is achieved via surface tint in M3.
  // We use shadow config for Levels 1-3.

  // ─── Typography ──────────────────────────────────────────
  static TextTheme _buildTextTheme(ColorScheme colors) {
    final base = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );
    return base.copyWith(
      // Headlines: semibold (w600), 28-32px
      headlineLarge: base.headlineLarge?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 32,
        height: 1.25,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 28,
        height: 1.29,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 24,
        height: 1.33,
      ),
      // Titles: medium/semibold, 16-22px
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 22,
        height: 1.27,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0.15,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.43,
        letterSpacing: 0.1,
      ),
      // Body: regular, 14-16px, letter-spacing 0.25-0.5px
      bodyLarge: base.bodyLarge?.copyWith(
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0.5,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 1.43,
        letterSpacing: 0.25,
      ),
      // Label: medium, 12-14px, letter-spacing 0.1-0.5px
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.43,
        letterSpacing: 0.1,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 12,
        height: 1.33,
        letterSpacing: 0.5,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.33,
        letterSpacing: 0.4,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 11,
        height: 1.45,
        letterSpacing: 0.5,
      ),
    );
  }

  // ─── Input Decoration ────────────────────────────────────
  static InputDecorationTheme _inputDecorationTheme(ColorScheme colors) {
    return InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        borderSide: BorderSide(color: colors.outline, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        borderSide: BorderSide(color: colors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
    );
  }

  // ─── Bottom Navigation Bar ──────────────────────────────
  static NavigationBarThemeData _navigationBarTheme(ColorScheme colors) {
    return NavigationBarThemeData(
      backgroundColor: colors.surface.withValues(alpha: 0.8),
      elevation: 0,
      indicatorColor: colors.secondaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    );
  }

  // ─── Elevated Button (FAB style) ─────────────────────────
  static ElevatedButtonThemeData _elevatedButtonTheme(ColorScheme colors) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: md),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        elevation: 3,
        shadowColor: colors.primary.withValues(alpha: 0.3),
      ),
    );
  }

  static FilledButtonThemeData _filledButtonTheme(ColorScheme colors) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: md),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    );
  }

  // ─── Card Theme ──────────────────────────────────────────
  static CardThemeData _cardTheme(ColorScheme colors) {
    return CardThemeData(
      elevation: 1,
      shadowColor: colors.primary.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: lg),
      color: colors.surfaceContainerHigh,
    );
  }

  // ─── Chip Theme ──────────────────────────────────────────
  static ChipThemeData _chipTheme(ColorScheme colors) {
    return ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: full),
      backgroundColor: colors.secondaryContainer,
      labelStyle: TextStyle(color: colors.onSecondaryContainer),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    );
  }

  // ─── Build ThemeData ─────────────────────────────────────
  static ThemeData lightTheme(ColorScheme? colorScheme) {
    final colors = colorScheme ?? AppColors.lightColorScheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colors,
      textTheme: _buildTextTheme(colors),
      inputDecorationTheme: _inputDecorationTheme(colors),
      navigationBarTheme: _navigationBarTheme(colors),
      elevatedButtonTheme: _elevatedButtonTheme(colors),
      filledButtonTheme: _filledButtonTheme(colors),
      cardTheme: _cardTheme(colors),
      chipTheme: _chipTheme(colors),
      scaffoldBackgroundColor: colors.surface,
    );
  }

  static ThemeData darkTheme(ColorScheme? colorScheme) {
    final colors = colorScheme ?? AppColors.darkColorScheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colors,
      textTheme: _buildTextTheme(colors),
      inputDecorationTheme: _inputDecorationTheme(colors),
      navigationBarTheme: _navigationBarTheme(colors),
      elevatedButtonTheme: _elevatedButtonTheme(colors),
      filledButtonTheme: _filledButtonTheme(colors),
      cardTheme: _cardTheme(colors),
      chipTheme: _chipTheme(colors),
      scaffoldBackgroundColor: colors.surface,
    );
  }
}
