// ============================================================
// [Core Layer] Application Constants
//
// Central source of truth for all magic numbers, thresholds,
// and configuration values used across the app.
//
// Why a constants class instead of top-level variables?
// Grouping under a class with a private constructor signals that
// these are namespace-scoped constants, not mutable globals.
// It also prevents accidental instantiation.
// ============================================================

/// Classifies the type of AI task to help the Orchestrator route correctly.
/// Simple tasks go to Gemma Nano (free). Complex tasks go to Gemini Pro.
enum AiTask {
  /// Quick summarization — eligible for on-device Gemma Nano if prompt < 500 chars.
  summarize,

  /// Extract action items from text — eligible for Gemma Nano.
  extractTasks,

  /// Rewrite with different tone — requires Gemini Pro for quality.
  changeTone,

  /// Deep semantic analysis for the Insights Dashboard — always Gemini Pro.
  generateInsights,

  /// Generate text embeddings for semantic search.
  generateEmbedding,

  /// Expand a short idea into a full paragraph — Flash model.
  expand,

  /// Fix spelling and grammar errors — Flash model.
  fixGrammar,

  /// Translate text to a target language — Flash model.
  translate,

  /// Format raw text as clean, structured markdown — Flash model.
  formatText,
}

/// Global application constants.
///
/// Import this wherever you need app-wide configuration values.
/// Never scatter string literals or magic numbers throughout the codebase.
class AppConstants {
  // Private constructor — this class is never instantiated.
  AppConstants._();

  // ── Budget Guardian ──────────────────────────────────────────
  /// Monthly cloud AI spend limit in USD.
  ///
  /// Hard cap enforced by [UsageRepository.isBudgetExceeded].
  /// When reached, all AI requests route to on-device Gemma Nano.
  static const double monthlyBudgetLimitUsd = 10.00;

  /// Warning threshold in USD — user is notified at this level.
  ///
  /// At 80% of the budget, a banner appears in the AI overlay menu
  /// to inform the user before they hit the hard cap.
  static const double budgetWarningThresholdUsd = 8.00;

  // ── AI Routing ───────────────────────────────────────────────
  /// Prompt length threshold in characters.
  ///
  /// Prompts shorter than this value are routed to on-device Gemma Nano
  /// (when available) instead of Gemini Pro. This controls cost:
  /// short prompts are cheap for on-device; long ones need cloud power.
  static const int localAiPromptThreshold = 500;

  // ── Note Categories ──────────────────────────────────────────
  /// All valid note categories including the meta-category 'All'.
  ///
  /// The [CategoryFilterChip] widget iterates this list.
  /// The domain layer validates categories against this list.
  static const List<String> noteCategories = [
    'All',
    'Work',
    'Ideas',
    'Personal',
  ];

  // ── Gemini Cost Estimation ───────────────────────────────────
  /// Gemini 1.5 Pro input token cost in USD per 1,000 tokens.
  static const double geminiProInputCostPer1kTokens = 0.00125;

  /// Gemini 1.5 Pro output token cost in USD per 1,000 tokens.
  static const double geminiProOutputCostPer1kTokens = 0.005;

  /// Gemini 1.5 Flash input token cost in USD per 1,000 tokens.
  static const double geminiFlashInputCostPer1kTokens = 0.000075;

  /// Gemini 1.5 Flash output token cost in USD per 1,000 tokens.
  static const double geminiFlashOutputCostPer1kTokens = 0.0003;

  // ── UI ───────────────────────────────────────────────────────
  /// Default animation duration used across the app.
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);

  /// Max notes shown in the insights generation prompt.
  ///
  /// Limiting to 20 notes caps the token count and cost for insights.
  static const int insightsNoteLimit = 20;
}
