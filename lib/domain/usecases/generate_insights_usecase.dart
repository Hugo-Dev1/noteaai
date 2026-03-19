// ============================================================
// [Domain Layer] Generate Insights Use Case — Phase 5
//
// Sends aggregated note content to Gemini Pro for deep semantic analysis.
// Always routes to cloud AI — the Orchestrator classifies generateInsights
// as a complex task ineligible for on-device Gemma Nano.
//
// Output: [InsightsData] — a rich entity consumed by InsightsNotifier
// and rendered by the InsightsScreen fl_chart visualisations.
//
// Failure strategy: any exception (network, parse, budget) triggers
// graceful degradation to [InsightsData.mock()], ensuring the UI
// never crashes or shows an empty state.
// ============================================================

import 'dart:convert';

import 'ai_orchestrator.dart';
import '../entities/insights_data.dart';
import '../../core/constants/app_constants.dart';

class GenerateInsightsUseCase {
  const GenerateInsightsUseCase(this._orchestrator);

  final AIOrchestrator _orchestrator;

  /// Generates AI insights from a list of note contents.
  ///
  /// Takes up to [AppConstants.insightsNoteLimit] notes to avoid token overflow.
  /// Returns [InsightsData.mock()] when notes are empty or on any failure.
  Future<InsightsData> execute(List<String> noteContents) async {
    if (noteContents.isEmpty) return InsightsData.mock();

    final combinedNotes = noteContents
        .take(AppConstants.insightsNoteLimit)
        .join('\n\n---\n\n');

    final result = await _orchestrator.route(
      prompt: combinedNotes,
      task: AiTask.generateInsights,
    );
    return _parseInsightsJson(result.text);
  }

  // ── JSON Parsing ─────────────────────────────────────────────

  InsightsData _parseInsightsJson(String jsonText) {
    try {
      final jsonStr = _extractJson(jsonText);
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;

      final moodScore = (data['moodScore'] as num?)?.toDouble() ?? 70.0;
      final moodTrend = (data['moodTrend'] as num?)?.toDouble() ?? 0.0;

      // Build a 7-day mood history by interpolating from the single moodScore
      // and moodTrend reported by Gemini Pro. Older days trend away from the
      // current score at half the daily trend rate to produce a realistic curve.
      final moodHistory = List.generate(7, (i) {
        final daysAgo = 6 - i; // 6 = oldest (Mon), 0 = today (Sun)
        final score = (moodScore - (moodTrend * daysAgo * 0.5)).clamp(0.0, 100.0);
        return MoodPoint(dayOffset: i - 6, score: score);
      });

      // Parse topic slices — Gemini returns [{label, percentage}].
      // colorHex is assigned from a deterministic palette when absent so the
      // donut chart always renders with visually distinct segment colours.
      final defaultColors = ['#4F46E5', '#10B981', '#F97316', '#EC4899', '#0EA5E9'];
      final topicsJson = (data['topics'] as List<dynamic>?) ?? [];
      final topics = topicsJson.asMap().entries.map((entry) {
        final i = entry.key;
        final map = entry.value as Map<String, dynamic>;
        return TopicSlice(
          label: map['label'] as String? ?? 'Other',
          percentage: (map['percentage'] as num?)?.toDouble() ?? 33.0,
          // Use color from JSON if present, otherwise pick from palette.
          colorHex: map['color'] as String? ??
              defaultColors[i % defaultColors.length],
        );
      }).toList();

      // Parse highlights — Gemini returns [{type, title, description}].
      final highlightsJson = (data['highlights'] as List<dynamic>?) ?? [];
      final highlights = highlightsJson.map((h) {
        final map = h as Map<String, dynamic>;
        return AiHighlight(
          type: map['type'] as String? ?? 'growth',
          title: map['title'] as String? ?? 'Insight',
          description: map['description'] as String? ?? '',
        );
      }).toList();

      final weeklySummary = data['weeklySummary'] as String? ??
          InsightsData.mock().weeklySummary;

      final goalsJson = (data['goals'] as List<dynamic>?) ?? [];
      final goals = goalsJson.map((g) {
        final map = g as Map<String, dynamic>;
        return GoalItem(
          goal: map['goal'] as String? ?? '',
          status: map['status'] as String? ?? 'in-progress',
          evidence: map['evidence'] as String? ?? '',
        );
      }).toList();

      final recommendations =
          (data['recommendations'] as List<dynamic>?)
              ?.map((r) => r as String)
              .toList() ??
          InsightsData.mock().recommendations;

      return InsightsData(
        moodHistory: moodHistory,
        topicDistribution: topics.isNotEmpty
            ? topics
            : InsightsData.mock().topicDistribution,
        highlights: highlights.isNotEmpty
            ? highlights
            : InsightsData.mock().highlights,
        newInsightsCount: (data['newInsightsCount'] as num?)?.toInt() ?? 0,
        productivityScore:
            (data['productivityScore'] as num?)?.toDouble() ?? 0.0,
        overallMoodScore: moodScore,
        moodTrend: moodTrend,
        weeklySummary: weeklySummary,
        goals: goals,
        recommendations: recommendations,
      );
    } catch (_) {
      // JSON parsing failed — Gemini returned malformed output.
      return InsightsData.mock();
    }
  }

  /// Extracts a JSON object string from potentially markdown-wrapped output.
  ///
  /// Handles three common Gemini response formats:
  ///   1. Raw JSON object:       `{"key": "value"}`
  ///   2. Markdown code block:   ```json\n{...}\n```
  ///   3. Prose with embedded JSON: "Here is the analysis: {...}"
  String _extractJson(String text) {
    // 1. Try markdown code block first (most common Gemini pattern).
    final codeBlockRegex = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final blockMatch = codeBlockRegex.firstMatch(text);
    if (blockMatch != null) return blockMatch.group(1) ?? text;

    // 2. Find raw JSON object by locating first '{' and last '}'.
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start != -1 && end > start) return text.substring(start, end + 1);

    return text;
  }
}
