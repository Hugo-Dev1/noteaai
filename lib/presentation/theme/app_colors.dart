// ============================================================
// [Presentation Layer] App Color Tokens
//
// Single source of truth for brand colors and semantic color tokens.
//
// Design rule: UI components MUST use colorScheme tokens (from Material 3)
// for all functional colors. The constants below are only used as INPUTS
// to the ColorScheme factory — never referenced directly in widgets.
//
// Why? Material 3 ColorScheme adapts to light/dark mode automatically.
// Hardcoding hex in widgets breaks dark mode and accessibility contrast.
// ============================================================

import 'package:flutter/material.dart';

/// Brand seed color used to generate the full Material 3 [ColorScheme].
///
/// [DynamicColorBuilder] in main.dart uses this as the fallback on iOS
/// and Android versions below 12 that don't support Monet theming.
const Color kSeedColor = Color(0xFF1325EC);

/// Semantic category color tokens.
///
/// These are VISUAL IDENTITY colors for category chips and note card borders.
/// They are NOT used for text on backgrounds (which would fail accessibility).
/// In widgets, map these to appropriate colorScheme tones for contrast.
class AppCategoryColors {
  // Private constructor — this class provides only static constants.
  AppCategoryColors._();

  /// Blue — Work category.
  static const Color work = Color(0xFF1325EC);

  /// Orange — Ideas category.
  static const Color ideas = Color(0xFFF97316);

  /// Emerald — Personal category.
  static const Color personal = Color(0xFF10B981);

  /// Purple — Creative category (reserved for Phase 4 expansion).
  static const Color creative = Color(0xFFA855F7);

  /// Returns the color for a given [category] string.
  ///
  /// Falls back to [work] color for unknown categories.
  static Color forCategory(String category) {
    return switch (category.toLowerCase()) {
      'work' => work,
      'ideas' => ideas,
      'personal' => personal,
      'creative' => creative,
      _ => work,
    };
  }
}
