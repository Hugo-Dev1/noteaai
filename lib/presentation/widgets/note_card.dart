// Part of: HomeScreen
// ============================================================
// [Presentation Layer] NoteCard Widget
//
// Displays a single note in the home screen masonry grid with
// glassmorphism styling, category badge, and flutter_animate entry.
//
// Design source: Home - AI Notes → masonry grid cards.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../domain/entities/note.dart';
import '../theme/app_colors.dart';

// ── Layout constants ──────────────────────────────────────────
const double _kBorderRadius = 16.0;
const double _kPadding = 16.0;
const double _kBadgeBorderRadius = 6.0;
const int _kSummaryMaxLines = 3;
const int _kTitleMaxLines = 2;

/// A card representing a single [Note] in the home screen masonry grid.
///
/// Displays title, AI summary, category badge, and relative timestamp.
/// Uses glassmorphism styling: semi-transparent surface with subtle border.
/// All colors are resolved from the active [ColorScheme] — never hardcoded.
///
/// Receives a [Note] entity directly — never a model. Stateless: all
/// interactions are delegated via callbacks for independent testability.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    this.onTap,
    this.onLongPress,
    this.onDelete,
  });

  final Note note;

  /// Called when the card is tapped (navigates to editor).
  final VoidCallback? onTap;

  /// Called on long press (shows action sheet).
  final VoidCallback? onLongPress;

  /// Called when the user confirms deletion from the overflow menu.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final categoryColor = AppCategoryColors.forCategory(note.category);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(_kBorderRadius),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(_kBorderRadius),
            border: Border.all(
              color: colorScheme.outline.withAlpha(25),
            ),
          ),
          padding: const EdgeInsets.all(_kPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header: badge + overflow icon ──────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _CategoryBadge(
                      label: note.category,
                      color: categoryColor,
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: _NoteOverflowMenu(note: note, onDelete: onDelete),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Title ──────────────────────────────────────────
              Text(
                note.title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: _kTitleMaxLines,
                overflow: TextOverflow.ellipsis,
              ),

              // ── Summary / Content preview ──────────────────────
              if (note.summary != null || note.content.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  note.summary ?? note.content,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withAlpha(153),
                    height: 1.5,
                  ),
                  maxLines: _kSummaryMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 12),

              // ── Timestamp ─────────────────────────────────────
              _RelativeTimestamp(
                dateTime: note.updatedAt,
                color: colorScheme.onSurface.withAlpha(128),
                style: textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Private sub-widgets ───────────────────────────────────────

/// Coloured pill badge for the note category.
class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(38),
        borderRadius: BorderRadius.circular(_kBadgeBorderRadius),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// Displays a human-readable relative timestamp (e.g. "2h ago", "Yesterday").
class _RelativeTimestamp extends StatelessWidget {
  const _RelativeTimestamp({
    required this.dateTime,
    required this.color,
    this.style,
  });

  final DateTime dateTime;
  final Color color;
  final TextStyle? style;

  String _format() {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${diff.inDays ~/ 7}w ago';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.schedule, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          _format(),
          style: (style ?? const TextStyle()).copyWith(color: color),
        ),
      ],
    );
  }
}

/// Three-dot overflow menu for a [NoteCard].
///
/// Shows a popup menu with a Delete action that triggers [onDelete].
class _NoteOverflowMenu extends StatelessWidget {
  const _NoteOverflowMenu({required this.note, this.onDelete});

  final Note note;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        size: 18,
        color: colorScheme.onSurface.withAlpha(100),
      ),
      padding: EdgeInsets.zero,
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 18),
              SizedBox(width: 8),
              Text('Delete'),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        if (value == 'delete') {
          showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Delete note?'),
              content: Text('"${note.title}" will be permanently deleted.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ).then((confirmed) {
            if (confirmed == true) onDelete?.call();
          });
        }
      },
    );
  }
}

/// Skeleton placeholder for a [NoteCard] shown during loading state.
///
/// Uses a pulsing animation to signal that content is being fetched.
class NoteCardSkeleton extends StatelessWidget {
  const NoteCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(_kBorderRadius),
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fade(begin: 0.4, end: 0.9, duration: 900.ms, curve: Curves.easeInOut);
  }
}
