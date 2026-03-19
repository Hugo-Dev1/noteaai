// ============================================================
// [Core Layer] BuildContext Extensions
//
// Convenience accessors for commonly used Flutter context properties.
// These shorten verbose expressions in widget build methods while
// maintaining full type safety.
//
// These are the ONLY Flutter-framework imports allowed in core/.
// The rest of core/ must remain framework-agnostic.
// ============================================================

import 'package:flutter/material.dart';

/// Convenience extensions on [BuildContext] for NoteAI widgets.
///
/// Example usage in a widget:
/// ```dart
/// final scheme = context.colorScheme;
/// final isSmall = context.screenWidth < 400;
/// ```
extension NoteAIContextExtensions on BuildContext {
  /// Shorthand for [Theme.of(context).colorScheme].
  ///
  /// Always use [colorScheme] tokens — never hardcode hex colors.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Shorthand for [Theme.of(context).textTheme].
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// The current screen width in logical pixels.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// The current screen height in logical pixels.
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Returns true when the screen width suggests a phone form factor.
  ///
  /// Used to conditionally apply compact layouts in NoteCard and Editor.
  bool get isSmallScreen => screenWidth < 600;

  /// Shorthand for showing a [SnackBar] with a simple message.
  ///
  /// Centralizes snackbar styling so all messages look consistent.
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
