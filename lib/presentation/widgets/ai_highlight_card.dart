// Part of: InsightsScreen
// ============================================================
// [Presentation Layer] AiHighlightCard Widget
//
// Expandable card displaying an AI-generated insight with a
// type-specific accent color (growth=green tint, alert=amber tint).
//
// Design source: AI Insights Dashboard → AI Highlights section.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

// ── Constants ─────────────────────────────────────────────────
const double _kIconPadding = 12.0;
const double _kBorderRadius = 16.0;

/// Semantic type of an AI-generated highlight.
enum AiHighlightType {
  /// Positive insight: uses a green tint.
  growth,

  /// Warning insight: uses an amber tint.
  alert,
}

/// An expandable card displaying a single AI-generated insight.
///
/// [type] determines the icon and tint color:
///   - [AiHighlightType.growth] → [Icons.psychology], green accent
///   - [AiHighlightType.alert] → [Icons.warning_amber_rounded], amber accent
///
/// Stagger behaviour is controlled by two mutually-exclusive params:
///   - [staggerIndex]: computed automatically as (400 + index * 80) ms.
///     Use this when rendering a dynamic list from [InsightsData.highlights].
///   - [animationDelay]: explicit [Duration] override for fixed-position cards.
///     When both are supplied, [staggerIndex] takes precedence.
class AiHighlightCard extends StatelessWidget {
  const AiHighlightCard({
    super.key,
    required this.title,
    required this.description,
    required this.type,
    this.staggerIndex,
    this.animationDelay = Duration.zero,
  });

  final String title;
  final String description;
  final AiHighlightType type;

  /// Zero-based list index for automatic stagger delay computation.
  /// When set, the delay is calculated as (400 + staggerIndex * 80) ms.
  final int? staggerIndex;

  /// Explicit delay. Ignored when [staggerIndex] is provided.
  final Duration animationDelay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (IconData icon, Color accentColor) = switch (type) {
      AiHighlightType.growth => (Icons.psychology_rounded, const Color(0xFF10B981)),
      AiHighlightType.alert => (Icons.warning_amber_rounded, const Color(0xFFF97316)),
    };

    // Compute effective animation delay: staggerIndex takes priority.
    final effectiveDelay = staggerIndex != null
        ? Duration(milliseconds: 400 + staggerIndex! * 80)
        : animationDelay;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(_kBorderRadius),
        border: Border.all(color: colorScheme.outline.withAlpha(25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Icon container ────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(_kIconPadding + 4),
            child: Container(
              padding: const EdgeInsets.all(_kIconPadding),
              decoration: BoxDecoration(
                color: accentColor.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: accentColor),
            ),
          ),

          // ── Text content ──────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withAlpha(153),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    )
        .animate(delay: effectiveDelay)
        .fadeIn(duration: 350.ms, curve: Curves.easeOut)
        .slideY(begin: 0.15, end: 0, duration: 350.ms, curve: Curves.easeOut);
  }
}
