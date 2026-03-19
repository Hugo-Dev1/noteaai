// ============================================================
// [Presentation Layer] App Theme Configuration
//
// Material 3 theme builder with Dynamic Color (Monet) support.
//
// Architecture decision: theme building is extracted into free functions
// (not a class) because theme is configuration data, not stateful behavior.
// This keeps the functions pure and trivially testable.
//
// Monet (Dynamic Color) strategy:
//   1. Android 12+: use system-generated ColorScheme (Monet)
//   2. All other platforms: derive ColorScheme from kSeedColor
// Both paths produce a valid Material 3 ColorScheme — the rest of
// the app never needs to know which path was taken.
// ============================================================

import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Builds the [ThemeData] from a dynamic [ColorScheme].
///
/// Called by [DynamicColorBuilder] in main.dart with either the
/// system-generated scheme (Android 12+) or the fallback scheme.
///
/// Why pass [colorScheme] and [brightness] separately?
/// Some Material 3 properties (e.g., shadows, text styles) depend on
/// brightness but are not part of ColorScheme. Passing both explicitly
/// avoids reading brightness from the scheme (which can be ambiguous).
ThemeData buildAppTheme({
  required ColorScheme colorScheme,
  required Brightness brightness,
}) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    brightness: brightness,
    // Typography — Inter font for premium feel.
    // Font files will be added in Phase 3 via google_fonts or assets.
    fontFamily: 'Inter',
    // AppBar: transparent with elevation 0 for full-bleed designs.
    // The home screen uses a custom SliverAppBar — this sets the default.
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: false,
    ),
    // Cards: slight elevation for depth in the masonry note grid.
    cardTheme: CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    // FAB: primaryContainer for softer visual weight than primary.
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primaryContainer,
      foregroundColor: colorScheme.onPrimaryContainer,
      shape: const CircleBorder(),
    ),
    // Input fields: filled style matching NoteAI's editor design.
    // BorderSide.none removes the underline — Material 3 filled style.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    // BottomNavigationBar: zero elevation, surface background.
    // Four-item bar with fixed type so all labels are always visible.
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurface.withAlpha(102),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

/// Generates a fallback [ColorScheme] from [kSeedColor].
///
/// Used when the device does not support Dynamic Color (iOS, Android < 12).
/// [ColorScheme.fromSeed] applies the Material 3 tonal palette algorithm
/// to derive all 30 color roles from a single seed.
ColorScheme buildFallbackColorScheme(Brightness brightness) {
  return ColorScheme.fromSeed(
    seedColor: kSeedColor,
    brightness: brightness,
  );
}
