// ============================================================
// [Core Layer] API Constants
//
// Model identifiers, environment variable keys, and API configuration.
// API keys are NEVER stored here — they are loaded from the .env file
// via flutter_dotenv at runtime.
//
// Why keep model IDs here instead of hardcoding in datasources?
// When Google updates model versioning (e.g., gemini-1.5 → gemini-2.0),
// one change here propagates to all datasources automatically.
// ============================================================

/// AI model identifiers and API configuration constants.
///
/// All datasource classes reference this file for model selection.
class ApiConstants {
  // Private constructor — this class is never instantiated.
  ApiConstants._();

  // ── Gemini Models ────────────────────────────────────────────
  /// Gemini 2.5 Flash — used for complex analysis and insight generation.
  ///
  /// Use for: [GenerateInsightsUseCase], multi-note analysis.
  static const String geminiProModel = 'gemini-2.5-flash';

  /// Gemini 3 Flash Preview — used for fast, cost-efficient simple tasks.
  ///
  /// Use for: summarize, extract tasks, tone change.
  static const String geminiFlashModel = 'gemini-3-flash-preview';

  /// Gemini text embedding model for semantic search.
  ///
  /// Used to generate 768-dimensional embedding vectors from note text.
  /// Enables similarity search when the user types a natural language query.
  static const String geminiEmbeddingModel = 'text-embedding-004';

  // ── Environment Variable Keys ────────────────────────────────
  /// URL base del backend de Vercel (proxy seguro para Gemini).
  ///
  /// Ejemplo: https://noteai-backend.vercel.app
  static const String vercelApiUrlEnv = 'VERCEL_API_URL';

  /// Secret compartido con el backend para autenticar requests.
  static const String vercelApiSecretEnv = 'VERCEL_API_SECRET';
}
