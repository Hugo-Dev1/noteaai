// Part of: InsightsScreen
// ============================================================
// [Presentation Layer] MoodTrackerCard Widget
//
// Line-chart card showing mood percentage and 7-day trend.
// Uses fl_chart LineChart with gradient fill under the curve.
//
// Design source: AI Insights Dashboard → Mood Tracker section.
// ============================================================

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

// ── Layout constants ──────────────────────────────────────────
const double _kChartHeight = 140.0;
const double _kBorderRadius = 16.0;
const double _kBarWidth = 2.5;

/// Card displaying a mood percentage and a 7-day mood trend line chart.
///
/// [percentage] is the positive mood score for the current period (0–100).
/// [trend] is the delta percentage vs. the previous period (can be negative).
/// [dataPoints] are [FlSpot] values for the line chart (x=day index, y=score).
///
/// All chart colors derive from [colorScheme.primary] — dark mode safe.
class MoodTrackerCard extends StatelessWidget {
  const MoodTrackerCard({
    super.key,
    required this.percentage,
    required this.trend,
    required this.dataPoints,
  });

  final double percentage;
  final double trend;
  final List<FlSpot> dataPoints;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isTrendPositive = trend >= 0;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(_kBorderRadius),
        border: Border.all(color: colorScheme.outline.withAlpha(25)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mood Tracker',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface.withAlpha(153),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${percentage.toStringAsFixed(0)}% Positive',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              // ── Trend badge ────────────────────────────────
              _TrendBadge(
                trend: trend,
                isPositive: isTrendPositive,
                colorScheme: colorScheme,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Line chart ────────────────────────────────────
          SizedBox(
            height: _kChartHeight,
            child: LineChart(
              _buildChartData(colorScheme),
            ),
          ),

          const SizedBox(height: 12),

          // ── Day labels ────────────────────────────────────
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _DayLabel('Mon'),
              _DayLabel('Tue'),
              _DayLabel('Wed'),
              _DayLabel('Thu'),
              _DayLabel('Fri'),
              _DayLabel('Sat'),
              _DayLabel('Sun'),
            ],
          ),
        ],
      ),
    );
  }

  LineChartData _buildChartData(ColorScheme colorScheme) {
    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: const FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: dataPoints,
          isCurved: true,
          color: colorScheme.primary,
          barWidth: _kBarWidth,
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colorScheme.primary.withAlpha(51),
                colorScheme.primary.withAlpha(0),
              ],
            ),
          ),
          dotData: FlDotData(
            checkToShowDot: (spot, barData) =>
                spot.x == (dataPoints.isNotEmpty
                    ? dataPoints.last.x
                    : -1),
            getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
              radius: 4,
              color: colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Private sub-widgets ───────────────────────────────────────

class _TrendBadge extends StatelessWidget {
  const _TrendBadge({
    required this.trend,
    required this.isPositive,
    required this.colorScheme,
  });

  final double trend;
  final bool isPositive;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final trendColor =
        isPositive ? const Color(0xFF10B981) : colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: trendColor.withAlpha(26),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            size: 16,
            color: trendColor,
          ),
          const SizedBox(width: 4),
          Text(
            '${trend.abs().toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: trendColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  const _DayLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: Theme.of(context).colorScheme.onSurface.withAlpha(102),
      ),
    );
  }
}
