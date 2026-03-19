// Part of: InsightsScreen
// ============================================================
// [Presentation Layer] TopicDonutChart Widget — Phase 5
//
// Donut PieChart showing note distribution across categories.
// Paired with a legend listing each slice label and percentage.
//
// Phase 5 change: Accepts domain [TopicSlice] entities directly
// (from InsightsData) rather than a widget-level model, removing
// the data duplication that existed in Phase 3.
//
// Design source: AI Insights Dashboard → Topic Distribution section.
// ============================================================

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/insights_data.dart';

// ── Layout constants ──────────────────────────────────────────
const double _kChartSize = 180.0;
const double _kCenterSpaceRadius = 50.0;
const double _kSectionRadius = 32.0;
const double _kBorderRadius = 16.0;

/// Donut chart displaying note distribution across topic categories.
///
/// [slices] is the domain [TopicSlice] list from [InsightsData].
/// The widget converts [TopicSlice.colorHex] to a [Color] using
/// [_hexToColor], with a safe fallback to [colorScheme.primary]
/// when Gemini returns a malformed or missing hex value.
///
/// The chart uses [centerSpaceRadius] to create the donut hole.
class TopicDonutChart extends StatelessWidget {
  const TopicDonutChart({
    super.key,
    required this.slices,
    this.totalLabel = 'Notes',
  });

  final List<TopicSlice> slices;

  /// Text shown in the donut hole.
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Resolve Color objects here so _buildSection and _LegendItem
    // can both reference the same computed colors without re-parsing.
    final resolvedColors = slices
        .map((s) => _hexToColor(s.colorHex, fallback: colorScheme.primary))
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(_kBorderRadius),
        border: Border.all(color: colorScheme.outline.withAlpha(25)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Donut chart ──────────────────────────────────
          Align(
            alignment: Alignment.center,
            child: SizedBox(
              width: _kChartSize,
              height: _kChartSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sections: List.generate(
                        slices.length,
                        (i) => _buildSection(slices[i], resolvedColors[i]),
                      ),
                      centerSpaceRadius: _kCenterSpaceRadius,
                      sectionsSpace: 2,
                      startDegreeOffset: -90,
                    ),
                  ),
                  // Center hole label
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        totalLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurface.withAlpha(128),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ── Legend: vertical list, each row scrollable if label is long
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(slices.length, (i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _LegendItem(
                  slice: slices[i],
                  color: resolvedColors[i],
                ),
              ),
            )),
          ),
        ],
      ),
    );
  }

  PieChartSectionData _buildSection(TopicSlice slice, Color color) {
    return PieChartSectionData(
      value: slice.percentage,
      color: color,
      radius: _kSectionRadius,
      showTitle: false,
    );
  }
}

// ── Private helpers ───────────────────────────────────────────

/// Converts a hex color string to a [Color].
///
/// Accepts formats: "#RRGGBB", "RRGGBB", "#RGB" (3-digit shorthand).
/// Returns [fallback] when [hex] is null, empty, or invalid — this
/// prevents a Gemini response with a typo from crashing the chart.
Color _hexToColor(String hex, {required Color fallback}) {
  try {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.isEmpty) return fallback;

    // Expand 3-digit shorthand (#RGB → #RRGGBB)
    final expanded = cleaned.length == 3
        ? cleaned.split('').map((c) => '$c$c').join()
        : cleaned;

    if (expanded.length != 6) return fallback;
    return Color(int.parse('FF$expanded', radix: 16));
  } catch (_) {
    return fallback;
  }
}

// ── Private sub-widgets ───────────────────────────────────────

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.slice, required this.color});

  final TopicSlice slice;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${slice.label} (${slice.percentage.toStringAsFixed(0)}%)',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
