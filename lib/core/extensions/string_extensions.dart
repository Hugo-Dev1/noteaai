// ============================================================
// [Core Layer] String Extensions
//
// Utility methods added to the [String] type via Dart extension methods.
// These are pure functions with no side effects — safe to use anywhere.
//
// Why extension methods over static utility functions?
// Extension methods read as natural English on the object:
//   note.content.truncated(100)  vs  StringUtils.truncate(note.content, 100)
// They are also discoverable via IDE autocomplete on String instances.
// ============================================================

/// Utility extensions on [String] for common NoteAI operations.
extension NoteAIStringExtensions on String {
  /// Truncates this string to [maxLength] characters, appending [ellipsis]
  /// if truncation occurred.
  ///
  /// Used in [NoteCard] widget to preview long note content.
  String truncated(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - ellipsis.length)}$ellipsis';
  }

  /// Returns true if this string is non-null and has non-whitespace characters.
  ///
  /// More readable than `string != null && string.trim().isNotEmpty`.
  bool get hasContent => trim().isNotEmpty;

  /// Capitalizes the first letter of this string.
  ///
  /// Used for displaying category names in [CategoryFilterChip].
  String get capitalized {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Estimates the token count of this string using a simple heuristic.
  ///
  /// Why a heuristic? The exact token count requires running the full
  /// tokenizer, which is not available client-side. The ~4 chars/token
  /// ratio is a widely-used approximation for English text (OpenAI docs).
  /// This is used for UI display only — actual billing comes from the API.
  int get estimatedTokenCount => (length / 4).ceil();

  /// Returns the word count of this string.
  ///
  /// Used in the editor toolbar to display reading time and length stats.
  int get wordCount =>
      trim().isEmpty ? 0 : trim().split(RegExp(r'\s+')).length;
}
