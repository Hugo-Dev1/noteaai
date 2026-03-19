// Part of: InsightsScreen
// ============================================================
// [Presentation Layer] StatCard Widget
//
// Compact metric card displaying a large value, a label, and an
// optional icon. Used in pairs in the InsightsScreen stat row.
//
// Design source: AI Insights Dashboard → small highlight stat cards.
// ============================================================

import 'package:flutter/material.dart';

// ── Layout constants ──────────────────────────────────────────
const double _kBorderRadius = 16.0;
const double _kPadding = 16.0;

/// A compact card showing a single numeric or text metric.
///
/// [value] is the headline figure displayed in [textTheme.headlineMedium].
/// [label] is the descriptive subtitle shown below the value.
/// [icon] is rendered in the top-right corner in the [accentColor].
/// [accentColor] tints both the icon and the card background.
///
/// When [accentColor] is null, falls back to [colorScheme.primaryContainer].
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.accentColor,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = accentColor ?? colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: accent.withAlpha(26),
        borderRadius: BorderRadius.circular(_kBorderRadius),
        border: Border.all(color: accent.withAlpha(51)),
      ),
      padding: const EdgeInsets.all(_kPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Icon (top) ────────────────────────────────────
          if (icon != null) ...[
            Icon(icon, size: 24, color: accent),
            const SizedBox(height: 12),
          ],

          // ── Value ─────────────────────────────────────────
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),

          const SizedBox(height: 2),

          // ── Label ─────────────────────────────────────────
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withAlpha(153),
            ),
          ),
        ],
      ),
    );
  }
}
