// ============================================================
// [Core Layer] TokenCalculator
//
// Pure utility for estimating Gemini API costs from token counts.
// Used by [AiRepositoryImpl] to compute the cost to record in
// [UsageRepository] after each API call.
//
// Why a dedicated utility instead of inline math?
// Pricing changes (Google updates rates) require a single-file fix.
// The logic is also independently unit-testable as a pure function.
// ============================================================

import '../constants/api_constants.dart';
import '../constants/app_constants.dart';

/// Utility for estimating Gemini API token counts and costs.
///
/// All methods are static — this class is never instantiated.
/// Prices are sourced from [AppConstants] to keep them centralized.
///
/// Pricing source: Google AI pricing (March 2026)
/// Gemini 1.5 Flash: $0.075/1M input, $0.30/1M output (under 128k)
/// Gemini 1.5 Pro:   $1.25/1M input,  $5.00/1M output (under 128k)
class TokenCalculator {
  // Private constructor — pure static utility.
  TokenCalculator._();

  // Gemini 1.5 Flash pricing (USD per 1M tokens)
  static const double _flashInputPer1M = 0.075;
  static const double _flashOutputPer1M = 0.30;

  // Gemini 1.5 Pro pricing (USD per 1M tokens)
  static const double _proInputPer1M = 1.25;
  static const double _proOutputPer1M = 5.00;

  /// Estimates token count from text.
  ///
  /// Rule of thumb: ~4 characters per token (English text).
  static int estimateTokens(String text) {
    return (text.length / 4).ceil();
  }

  /// Calculates the estimated USD cost for a Gemini API call.
  ///
  /// Dispatches to Pro or Flash pricing based on [model] identifier.
  static double calculateCost({
    required String model,
    required int inputTokens,
    required int outputTokens,
  }) {
    const double oneMillion = 1000000.0;
    if (model == ApiConstants.geminiProModel) {
      return (inputTokens / oneMillion) * _proInputPer1M +
          (outputTokens / oneMillion) * _proOutputPer1M;
    }
    // Default to Flash pricing for all other models.
    return (inputTokens / oneMillion) * _flashInputPer1M +
        (outputTokens / oneMillion) * _flashOutputPer1M;
  }

  /// Formats cost as a human-readable string.
  static String formatCost(double costUsd) {
    if (costUsd < 0.001) return r'<$0.001';
    return '\$${costUsd.toStringAsFixed(4)}';
  }

  /// Estimates the USD cost of a Gemini 1.5 Pro API call.
  ///
  /// Uses Gemini 1.5 Pro pricing constants from [AppConstants].
  static double estimateProCost({
    required int inputTokens,
    required int outputTokens,
  }) {
    final inputCost =
        (inputTokens / 1000) * AppConstants.geminiProInputCostPer1kTokens;
    final outputCost =
        (outputTokens / 1000) * AppConstants.geminiProOutputCostPer1kTokens;
    return inputCost + outputCost;
  }

  /// Estimates the USD cost of a Gemini 1.5 Flash API call.
  ///
  /// Flash is ~16x cheaper than Pro for input tokens — use it for
  /// simple tasks (summarize, extract tasks, tone change).
  static double estimateFlashCost({
    required int inputTokens,
    required int outputTokens,
  }) {
    final inputCost =
        (inputTokens / 1000) * AppConstants.geminiFlashInputCostPer1kTokens;
    final outputCost =
        (outputTokens / 1000) * AppConstants.geminiFlashOutputCostPer1kTokens;
    return inputCost + outputCost;
  }

  /// Returns the remaining budget in USD given current [totalSpent].
  ///
  /// Returns 0.0 if [totalSpent] has already exceeded the limit.
  static double remainingBudget(double totalSpent) {
    final remaining = AppConstants.monthlyBudgetLimitUsd - totalSpent;
    return remaining < 0 ? 0.0 : remaining;
  }

  /// Returns the budget usage percentage (0.0 to 100.0).
  ///
  /// Used by the budget progress bar in the AI overlay menu.
  static double budgetUsagePercent(double totalSpent) {
    return (totalSpent / AppConstants.monthlyBudgetLimitUsd * 100)
        .clamp(0.0, 100.0);
  }
}
