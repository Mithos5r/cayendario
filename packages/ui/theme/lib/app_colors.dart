import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  // ─── Light ───────────────────────────────────────────────
  static const lightPrimary = Color(0xff7e4a8a);
  static const lightOnPrimary = Color(0xffffffff);
  static const lightPrimaryContainer = Color(0xffce93d8);
  static const lightOnPrimaryContainer = Color(0xff592865);

  static const lightSecondary = Color(0xff006398);
  static const lightOnSecondary = Color(0xffffffff);
  static const lightSecondaryContainer = Color(0xff6cbdfe);
  static const lightOnSecondaryContainer = Color(0xff004b75);

  static const lightTertiary = Color(0xff006a63);
  static const lightOnTertiary = Color(0xffffffff);
  static const lightTertiaryContainer = Color(0xff4fb8ae);
  static const lightOnTertiaryContainer = Color(0xff004540);

  static const lightError = Color(0xffba1a1a);
  static const lightOnError = Color(0xffffffff);
  static const lightErrorContainer = Color(0xffffdad6);
  static const lightOnErrorContainer = Color(0xff93000a);

  static const lightSurface = Color(0xfffdf7ff);
  static const lightOnSurface = Color(0xff1c1b20);
  static const lightSurfaceVariant = Color(0xffe6e1e8);
  static const lightOnSurfaceVariant = Color(0xff4d444d);

  static const lightOutline = Color(0xff7f747e);
  static const lightOutlineVariant = Color(0xffd0c2ce);
  static const lightInverseSurface = Color(0xff322f35);
  static const lightInverseOnSurface = Color(0xfff5eff7);
  static const lightInversePrimary = Color(0xffefb1f9);
  static const lightSurfaceTint = Color(0xff7e4a8a);
  static const lightShadow = Color(0xff000000);
  static const lightScrim = Color(0xff000000);

  // ─── Dark ────────────────────────────────────────────────
  static const darkPrimary = Color(0xffefb1f9);
  static const darkOnPrimary = Color(0xff381e43);
  static const darkPrimaryContainer = Color(0xff643370);
  static const darkOnPrimaryContainer = Color(0xfffdd6ff);

  static const darkSecondary = Color(0xff94ccff);
  static const darkOnSecondary = Color(0xff00344c);
  static const darkSecondaryContainer = Color(0xff004b74);
  static const darkOnSecondaryContainer = Color(0xffcde5ff);

  static const darkTertiary = Color(0xff71d7cd);
  static const darkOnTertiary = Color(0xff003733);
  static const darkTertiaryContainer = Color(0xff00504a);
  static const darkOnTertiaryContainer = Color(0xff8ef4e9);

  static const darkError = Color(0xffffb4ab);
  static const darkOnError = Color(0xff690005);
  static const darkErrorContainer = Color(0xff93000a);
  static const darkOnErrorContainer = Color(0xffffdad6);

  static const darkSurface = Color(0xff1c1b20);
  static const darkOnSurface = Color(0xfff5eff7);
  static const darkSurfaceVariant = Color(0xff4d444d);
  static const darkOnSurfaceVariant = Color(0xffcac4cc);

  static const darkOutline = Color(0xff948e96);
  static const darkOutlineVariant = Color(0xff4d444d);
  static const darkInverseSurface = Color(0xfff5eff7);
  static const darkInverseOnSurface = Color(0xff322f35);
  static const darkInversePrimary = Color(0xff7e4a8a);
  static const darkSurfaceTint = Color(0xffefb1f9);
  static const darkShadow = Color(0xff000000);
  static const darkScrim = Color(0xff000000);

  // ─── Light ColorScheme ───────────────────────────────────
  static ColorScheme get lightColorScheme => const ColorScheme(
        brightness: Brightness.light,
        primary: lightPrimary,
        onPrimary: lightOnPrimary,
        primaryContainer: lightPrimaryContainer,
        onPrimaryContainer: lightOnPrimaryContainer,
        secondary: lightSecondary,
        onSecondary: lightOnSecondary,
        secondaryContainer: lightSecondaryContainer,
        onSecondaryContainer: lightOnSecondaryContainer,
        tertiary: lightTertiary,
        onTertiary: lightOnTertiary,
        tertiaryContainer: lightTertiaryContainer,
        onTertiaryContainer: lightOnTertiaryContainer,
        error: lightError,
        onError: lightOnError,
        errorContainer: lightErrorContainer,
        onErrorContainer: lightOnErrorContainer,
        surface: lightSurface,
        onSurface: lightOnSurface,
        surfaceContainerHighest: lightSurfaceVariant,
        onSurfaceVariant: lightOnSurfaceVariant,
        outline: lightOutline,
        outlineVariant: lightOutlineVariant,
        inverseSurface: lightInverseSurface,
        inversePrimary: lightInversePrimary,
        shadow: lightShadow,
        scrim: lightScrim,
      );

  // ─── Dark ColorScheme ────────────────────────────────────
  static ColorScheme get darkColorScheme => const ColorScheme(
        brightness: Brightness.dark,
        primary: darkPrimary,
        onPrimary: darkOnPrimary,
        primaryContainer: darkPrimaryContainer,
        onPrimaryContainer: darkOnPrimaryContainer,
        secondary: darkSecondary,
        onSecondary: darkOnSecondary,
        secondaryContainer: darkSecondaryContainer,
        onSecondaryContainer: darkOnSecondaryContainer,
        tertiary: darkTertiary,
        onTertiary: darkOnTertiary,
        tertiaryContainer: darkTertiaryContainer,
        onTertiaryContainer: darkOnTertiaryContainer,
        error: darkError,
        onError: darkOnError,
        errorContainer: darkErrorContainer,
        onErrorContainer: darkOnErrorContainer,
        surface: darkSurface,
        onSurface: darkOnSurface,
        surfaceContainerHighest: darkSurfaceVariant,
        onSurfaceVariant: darkOnSurfaceVariant,
        outline: darkOutline,
        outlineVariant: darkOutlineVariant,
        inverseSurface: darkInverseSurface,
        inversePrimary: darkInversePrimary,
        shadow: darkShadow,
        scrim: darkScrim,
      );
}
