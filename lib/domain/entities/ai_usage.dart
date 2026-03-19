// ============================================================
// [Domain Layer] AiUsage Entity
//
// Tracks cloud AI consumption for the Budget Guardian feature.
// Pure Dart — no external dependencies.
//
// Why track usage in the domain layer?
// The $10/month budget cap is a BUSINESS RULE, not a UI concern.
// By modeling it here, the UsageRepository enforces it before any
// API call reaches the data layer, regardless of which screen
// triggered the request.
// ============================================================

/// Represents the AI API usage record for a billing period.
///
/// The app enforces a hard monthly spend cap defined in [AppConstants.monthlyBudgetLimitUsd].
/// Each [AiUsage] record tracks one billing month. When [totalCostUsd] reaches
/// the cap, [AiRepository] routes all requests to on-device Gemma Nano.
class AiUsage {
  const AiUsage({
    required this.id,
    required this.month,
    required this.year,
    required this.totalInputTokens,
    required this.totalOutputTokens,
    required this.totalCostUsd,
    required this.requestCount,
  });

  final int id;

  /// Billing month (1–12).
  final int month;

  /// Billing year (e.g., 2025).
  final int year;

  /// Cumulative input tokens sent to Gemini API this month.
  final int totalInputTokens;

  /// Cumulative output tokens received from Gemini API this month.
  final int totalOutputTokens;

  /// Estimated cost in USD based on Gemini 1.5 Pro pricing.
  /// Computed by [TokenCalculator] from the token counts above.
  final double totalCostUsd;

  /// Total number of Gemini API calls made this month.
  final int requestCount;

  /// Returns true if the monthly budget cap has been reached.
  /// This is a pure domain rule — no infrastructure knowledge required.
  bool isBudgetExceeded(double limitUsd) => totalCostUsd >= limitUsd;

  AiUsage copyWith({
    int? id,
    int? month,
    int? year,
    int? totalInputTokens,
    int? totalOutputTokens,
    double? totalCostUsd,
    int? requestCount,
  }) {
    return AiUsage(
      id: id ?? this.id,
      month: month ?? this.month,
      year: year ?? this.year,
      totalInputTokens: totalInputTokens ?? this.totalInputTokens,
      totalOutputTokens: totalOutputTokens ?? this.totalOutputTokens,
      totalCostUsd: totalCostUsd ?? this.totalCostUsd,
      requestCount: requestCount ?? this.requestCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AiUsage &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
