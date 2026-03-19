// ============================================================
// [Domain Layer] AI Repository Interface
//
// Defines the contract for all AI operations.
// The Orchestrator uses this interface — never concrete implementations.
//
// Two execution paths:
//   processLocal  → Gemma Nano (on-device, free, offline-capable)
//   processCloud  → Gemini Pro/Flash (cloud, tracked, billed)
//
// CloudAiResult carries token usage so the Budget Guardian can record
// accurate cost data after every successful cloud call.
// ============================================================

import '../../core/constants/app_constants.dart';

/// Result from a cloud AI call, including token usage for billing.
///
/// Returned by [AiRepository.processCloud] so the caller (AIOrchestrator)
/// can record usage in [UsageRepository] without coupling to the datasource.
class CloudAiResult {
  const CloudAiResult({
    required this.text,
    required this.modelUsed,
    required this.inputTokens,
    required this.outputTokens,
    required this.estimatedCostUsd,
  });

  /// The AI-generated text output.
  final String text;

  /// Model identifier that processed the request (e.g. 'gemini-1.5-flash').
  final String modelUsed;

  /// Input token count reported or estimated for the request.
  final int inputTokens;

  /// Output token count reported or estimated for the response.
  final int outputTokens;

  /// Estimated cost in USD, computed by [TokenCalculator].
  final double estimatedCostUsd;
}

/// Contract for AI processing operations.
///
/// Two paths:
///   - [processLocal]: Gemma Nano on-device — free, private, no network.
///   - [processCloud]: Gemini Pro/Flash cloud — tracked, billed, requires network.
///
/// Implemented by [AiRepositoryImpl] in the data layer.
/// Consumed exclusively by [AIOrchestrator] in the domain layer.
abstract class AiRepository {
  /// Process a request using on-device Gemma Nano.
  ///
  /// Free, private, no network required.
  /// Throws [Exception] if Gemma Nano is not available on this device.
  Future<String> processLocal({
    required String prompt,
    required AiTask task,
  });

  /// Process a request using Gemini Pro or Flash (cloud).
  ///
  /// Tracked and billed — caller must record the returned [CloudAiResult]
  /// via [UsageRepository.recordApiCall] for Budget Guardian accounting.
  Future<CloudAiResult> processCloud({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  });

  /// Generate semantic embeddings for a text string.
  ///
  /// Used by the semantic search feature to index notes.
  /// Returns a 768-dimensional vector (text-embedding-004 model).
  Future<List<double>> generateEmbedding(String text);
}
