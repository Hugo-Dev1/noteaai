// ============================================================
// [Domain Layer] Insights Data Entities
// Pure Dart models representing AI-generated analytics.
// These are parsed from Gemini Pro's JSON response and displayed
// in the Insights Dashboard with fl_chart visualizations.
//
// Design decision: InsightsData lives in the domain layer (not data layer)
// because it is consumed by the presentation layer directly —
// it is the output contract of GenerateInsightsUseCase, not an Isar schema.
// ============================================================

import 'package:fl_chart/fl_chart.dart';

/// A snapshot of AI-generated insights captured at a specific point in time.
/// Stored in the local history so users can track how their notes evolve.
class InsightsSnapshot {
  const InsightsSnapshot({required this.data, required this.generatedAt});

  final InsightsData data;
  final DateTime generatedAt;
}

/// A single mood measurement point for the LineChart timeline.
class MoodPoint {
  const MoodPoint({required this.dayOffset, required this.score});

  /// Day offset from today (0 = today, -6 = 6 days ago).
  final int dayOffset;

  /// Mood score 0–100.
  final double score;

  /// Converts to a [FlSpot] using the array index as x-axis value (0–6).
  /// Note: We use a plain index as x so fl_chart renders evenly-spaced points.
  FlSpot toFlSpot(int index) => FlSpot(index.toDouble(), score);
}

/// A topic category slice for the donut PieChart.
///
/// [colorHex] carries the raw hex string from Gemini's JSON response.
/// The presentation layer calls [parseColor] to materialise the [Color].
class TopicSlice {
  const TopicSlice({
    required this.label,
    required this.percentage,
    required this.colorHex,
  });

  final String label;

  /// Percentage 0–100.
  final double percentage;

  /// Hex color string, e.g. "#1325EC" or "10B981".
  final String colorHex;
}

/// An AI-generated textual insight shown as an expandable card.
class AiHighlight {
  const AiHighlight({
    required this.type,
    required this.title,
    required this.description,
  });

  /// 'growth' = positive insight, 'alert' = warning/concern.
  final String type;
  final String title;
  final String description;

  bool get isAlert => type == 'alert';
}

/// A goal detected in the user's notes.
class GoalItem {
  const GoalItem({
    required this.goal,
    required this.status,
    required this.evidence,
  });

  final String goal;

  /// 'in-progress', 'completed', or 'at-risk'
  final String status;

  final String evidence;
}

/// The complete insights payload returned by [GenerateInsightsUseCase].
///
/// The factory constructor [InsightsData.mock()] is used:
///   - On initial load before the user triggers a refresh.
///   - As a graceful degradation fallback when AI parsing fails.
///   This guarantees the UI always has something meaningful to render.
class InsightsData {
  const InsightsData({
    required this.moodHistory,
    required this.topicDistribution,
    required this.highlights,
    required this.newInsightsCount,
    required this.productivityScore,
    required this.overallMoodScore,
    required this.moodTrend,
    this.weeklySummary = 'No weekly summary yet. Analyze your notes to generate one.',
    this.goals = const [],
    this.recommendations = const ['Write more consistently to unlock better insights.'],
  });

  final List<MoodPoint> moodHistory;
  final List<TopicSlice> topicDistribution;
  final List<AiHighlight> highlights;
  final int newInsightsCount;

  /// 0–100 productivity score.
  final double productivityScore;

  /// 0–100 overall mood score.
  final double overallMoodScore;

  /// Positive = improving trend, negative = declining.
  final double moodTrend;

  /// Plain-text summary of the user's week.
  final String weeklySummary;

  /// Goals detected in the user's notes.
  final List<GoalItem> goals;

  /// AI-generated actionable recommendations.
  final List<String> recommendations;

  /// Returns deterministic mock data for development/preview.
  ///
  /// Used when AI is unavailable or no notes exist.
  /// Ensures the dashboard never shows an empty state.
  factory InsightsData.mock() {
    return const InsightsData(
      moodHistory: [
        MoodPoint(dayOffset: -6, score: 62),
        MoodPoint(dayOffset: -5, score: 70),
        MoodPoint(dayOffset: -4, score: 65),
        MoodPoint(dayOffset: -3, score: 74),
        MoodPoint(dayOffset: -2, score: 71),
        MoodPoint(dayOffset: -1, score: 76),
        MoodPoint(dayOffset: 0, score: 78),
      ],
      topicDistribution: [
        TopicSlice(label: 'Work', percentage: 45, colorHex: '#4F46E5'),
        TopicSlice(label: 'Personal', percentage: 30, colorHex: '#10B981'),
        TopicSlice(label: 'Ideas', percentage: 25, colorHex: '#F97316'),
      ],
      highlights: [
        AiHighlight(
          type: 'growth',
          title: 'Growth Mindset Detected',
          description:
              'Your recent notes show consistent use of learning-oriented '
              'language. You\'ve mentioned "improve", "learn", and "experiment" '
              '23 times this week — a strong indicator of a growth mindset.',
        ),
        AiHighlight(
          type: 'alert',
          title: 'Burnout Risk Detected',
          description:
              'Notes from the past 3 evenings were created after 10 PM and '
              'contain stress markers. Consider scheduling dedicated recovery '
              'time this weekend.',
        ),
      ],
      newInsightsCount: 12,
      productivityScore: 89,
      overallMoodScore: 78,
      moodTrend: 5,
    );
  }
}
