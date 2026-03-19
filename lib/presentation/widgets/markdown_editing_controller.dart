// ============================================================
// [Presentation Layer] MarkdownEditingController
//
// Custom TextEditingController that applies inline styles to
// markdown syntax while editing:
//   **bold**   → bold weight (syntax chars visible but styled)
//   _italic_   → italic style
//   ***bold+italic*** → both
//   `code`     → monospace + tinted background color
//
// The raw syntax stays visible so the user can still edit it.
// Use MarkdownBody (Preview mode) to hide syntax entirely.
// ============================================================

import 'package:flutter/material.dart';

/// A [TextEditingController] that applies live inline styles to
/// common Markdown patterns while the user types.
class MarkdownEditingController extends TextEditingController {
  // Ordered so that longer/more-specific patterns match first.
  static final _pattern = RegExp(
    r'(\*\*\*(.+?)\*\*\*'  // ***bold+italic***
    r'|\*\*(.+?)\*\*'       // **bold**
    r'|_(.+?)_'             // _italic_
    r'|`(.+?)`)',            // `code`
    dotAll: false,
  );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? const TextStyle();
    final colorScheme = Theme.of(context).colorScheme;
    return TextSpan(
      style: base,
      children: _buildSpans(text, base, colorScheme),
    );
  }

  List<InlineSpan> _buildSpans(
    String text,
    TextStyle base,
    ColorScheme colorScheme,
  ) {
    final spans = <InlineSpan>[];
    int lastEnd = 0;

    for (final match in _pattern.allMatches(text)) {
      // Plain text segment before this match
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }

      final raw = match.group(0)!;
      TextStyle styledText;

      if (match.group(1) != null && raw.startsWith('***')) {
        // ***bold + italic***
        styledText = base.copyWith(
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
          color: colorScheme.primary,
        );
      } else if (raw.startsWith('**')) {
        // **bold**
        styledText = base.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurface,
        );
      } else if (raw.startsWith('_')) {
        // _italic_
        styledText = base.copyWith(
          fontStyle: FontStyle.italic,
          color: colorScheme.onSurface.withAlpha(200),
        );
      } else {
        // `code`
        styledText = base.copyWith(
          fontFamily: 'monospace',
          backgroundColor: colorScheme.surfaceContainerHighest,
          color: colorScheme.tertiary,
          fontSize: (base.fontSize ?? 14) * 0.9,
        );
      }

      spans.add(TextSpan(text: raw, style: styledText));
      lastEnd = match.end;
    }

    // Remaining plain text
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return spans;
  }
}
