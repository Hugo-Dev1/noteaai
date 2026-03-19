// Part of: EditorScreen
// ============================================================
// [Presentation Layer] MarkdownToolbar Widget
//
// Horizontal formatting toolbar docked above the keyboard in EditorScreen.
// Provides Bold, Italic, BulletList, Link, Image shortcuts + Preview button.
//
// Design source: Note Editor → bottom toolbar with formatting buttons.
// ============================================================

import 'package:flutter/material.dart';

// ── Layout constants ──────────────────────────────────────────
const double _kButtonBorderRadius = 8.0;
const double _kIconSize = 20.0;
const double _kButtonMinSize = 36.0;

/// Formatting toolbar for the note editor.
///
/// Displays two logical groups separated by a [VerticalDivider]:
///   - Group 1: Bold, Italic, BulletList, Link, Image
///   - Group 2: Preview toggle button
///
/// Each formatting action is exposed as a separate callback so the parent
/// [EditorScreen] can integrate with the [TextEditingController] directly.
/// This keeps the toolbar stateless and independently testable.
class MarkdownToolbar extends StatelessWidget {
  const MarkdownToolbar({
    super.key,
    this.onBold,
    this.onItalic,
    this.onBulletList,
    this.onLink,
    this.onImage,
    this.onPreview,
    this.isPreviewActive = false,
  });

  final VoidCallback? onBold;
  final VoidCallback? onItalic;
  final VoidCallback? onBulletList;
  final VoidCallback? onLink;
  final VoidCallback? onImage;
  final VoidCallback? onPreview;

  /// When true, the Preview button shows an active/filled state.
  final bool isPreviewActive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(
            height: 1,
            color: colorScheme.outline.withAlpha(51),
          ),
          Row(
            children: [
              // ── Scrollable formatting group ───────────────
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const SizedBox(width: 4),
                      _ToolbarIconButton(
                        icon: Icons.format_bold,
                        tooltip: 'Bold',
                        onPressed: onBold,
                      ),
                      _ToolbarIconButton(
                        icon: Icons.format_italic,
                        tooltip: 'Italic',
                        onPressed: onItalic,
                      ),
                      _ToolbarIconButton(
                        icon: Icons.format_list_bulleted,
                        tooltip: 'Bullet List',
                        onPressed: onBulletList,
                      ),
                      _ToolbarIconButton(
                        icon: Icons.link,
                        tooltip: 'Insert Link',
                        onPressed: onLink,
                      ),
                      _ToolbarIconButton(
                        icon: Icons.image_outlined,
                        tooltip: 'Insert Image',
                        onPressed: onImage,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Divider ───────────────────────────────────
              VerticalDivider(
                indent: 10,
                endIndent: 10,
                color: colorScheme.outline.withAlpha(77),
              ),

              // ── Preview button (always visible) ──────────
              _PreviewButton(
                isActive: isPreviewActive,
                onPressed: onPreview,
              ),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Private sub-widgets ───────────────────────────────────────

/// A single icon button in the markdown toolbar.
class _ToolbarIconButton extends StatelessWidget {
  const _ToolbarIconButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return IconButton(
      icon: Icon(icon, size: _kIconSize),
      tooltip: tooltip,
      color: colorScheme.onSurface.withAlpha(179),
      constraints: const BoxConstraints(
        minWidth: _kButtonMinSize,
        minHeight: _kButtonMinSize,
      ),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kButtonBorderRadius),
        ),
      ),
      onPressed: onPressed,
    );
  }
}

/// Preview toggle button — styled as a filled pill when active.
class _PreviewButton extends StatelessWidget {
  const _PreviewButton({required this.isActive, this.onPressed});

  final bool isActive;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor:
            isActive ? colorScheme.primary : colorScheme.primaryContainer,
        foregroundColor:
            isActive ? colorScheme.onPrimary : colorScheme.onPrimaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(0, 32),
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.preview_outlined, size: 16),
      label: const Text(
        'Preview',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
