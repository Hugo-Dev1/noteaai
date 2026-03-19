// ============================================================
// [Domain Layer] AI Orchestrator — The Selective Intelligence Brain
//
// This is the most architecturally significant component of NoteAI.
// It implements the "Selective Intelligence" pattern:
//   - Routes simple, short tasks to on-device Gemma Nano (FREE)
//   - Routes complex or long tasks to Gemini Pro/Flash (TRACKED, BUDGETED)
//
// Decision tree:
//   1. Budget blocked? → attempt local AI (only free path left)
//   2. Simple task + short prompt? → try Gemma Nano first
//      - If Gemma unavailable → fall through to cloud
//   3. Otherwise → Gemini Pro/Flash (record usage via UsageRepository)
//
// Callers (use cases and providers) never interact with GeminiDataSource
// or GemmaDataSource directly — all routing is encapsulated here.
// ============================================================

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../repositories/ai_repository.dart';
import '../repositories/usage_repository.dart';

/// Result of an AI operation, including metadata for debugging and analytics.
class AiResult {
  const AiResult({
    required this.text,
    required this.modelUsed,
    required this.wasLocalAi,
    this.tokensUsed = 0,
    this.costUsd = 0.0,
  });

  /// The AI-generated text output.
  final String text;

  /// Which model processed this request ('gemma_nano', 'gemini-1.5-flash', 'gemini-1.5-pro').
  final String modelUsed;

  /// True if on-device Gemma Nano was used (zero cost).
  final bool wasLocalAi;

  /// Approximate tokens consumed (0 for local AI).
  final int tokensUsed;

  /// Estimated cost in USD (0.0 for local AI).
  final double costUsd;
}

/// The central AI routing engine of NoteAI.
///
/// Injected via Riverpod into all AI use cases. Never instantiated directly.
/// All routing decisions are pure domain logic — no infrastructure imports.
class AIOrchestrator {
  const AIOrchestrator({
    required this.aiRepository,
    required this.usageRepository,
  });

  final AiRepository aiRepository;
  final UsageRepository usageRepository;

  /// Routes an AI request to the optimal model based on budget status,
  /// task complexity, and prompt length.
  ///
  /// The routing order is:
  ///   1. If budget is blocked → only local AI is available (free path).
  ///   2. If task is simple and prompt is short → try local AI first.
  ///      Falls back to cloud if local is unavailable.
  ///   3. Otherwise → cloud AI (Gemini Pro/Flash) with usage recording.
  Future<AiResult> route({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) async {
    // ── Step 1: Budget Guardian gate ───────────────────────────
    final budgetBlocked = await usageRepository.isBudgetExceeded();

    if (budgetBlocked) {
      // Budget exhausted — only the free on-device path is permitted.
      // If Gemma is also unavailable, this will surface as an exception
      // that the UI handles with a user-friendly budget-exceeded message.
      if (kDebugMode) {
        debugPrint(
          '[AIOrchestrator] Budget blocked — forcing local AI for task=$task',
        );
      }
      return _routeToLocalAi(prompt: prompt, task: task);
    }

    // ── Step 2: Complexity-based routing ───────────────────────
    final eligibleForLocal = _isEligibleForLocalAi(task, prompt);

    if (eligibleForLocal) {
      try {
        return await _routeToLocalAi(prompt: prompt, task: task);
      } catch (_) {
        // Gemma Nano unavailable on this device — fall through to cloud.
        if (kDebugMode) {
          debugPrint(
            '[AIOrchestrator] Local AI unavailable, falling back to cloud '
            'for task=$task',
          );
        }
      }
    }

    // ── Step 3: Cloud AI (Gemini Pro/Flash) ────────────────────
    return _routeToCloudAi(prompt: prompt, task: task, params: params);
  }

  // ── Private routing helpers ─────────────────────────────────

  /// Returns true if a task qualifies for on-device Gemma Nano.
  ///
  /// Criteria (both must be true):
  ///   - Task type is one of the "simple" categories.
  ///   - Prompt is shorter than [AppConstants.localAiPromptThreshold] chars.
  bool _isEligibleForLocalAi(AiTask task, String prompt) {
    final isSimpleTask =
        task == AiTask.summarize || task == AiTask.extractTasks;
    final isShortPrompt = prompt.length < AppConstants.localAiPromptThreshold;
    return isSimpleTask && isShortPrompt;
  }

  Future<AiResult> _routeToLocalAi({
    required String prompt,
    required AiTask task,
  }) async {
    if (kDebugMode) {
      debugPrint('[AIOrchestrator] Routing to local AI (gemma_nano) | task=$task');
    }
    final text = await aiRepository.processLocal(prompt: prompt, task: task);
    return AiResult(
      text: text,
      modelUsed: 'gemma_nano',
      wasLocalAi: true,
    );
  }

  Future<AiResult> _routeToCloudAi({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) async {
    final result = await aiRepository.processCloud(
      prompt: prompt,
      task: task,
      params: params,
    );

    // Record usage for Budget Guardian — must happen after every successful
    // cloud call so the monthly spend cap is enforced accurately.
    await usageRepository.recordApiCall(
      inputTokens: result.inputTokens,
      outputTokens: result.outputTokens,
      costUsd: result.estimatedCostUsd,
    );

    if (kDebugMode) {
      debugPrint(
        '[AIOrchestrator] Cloud call complete | model=${result.modelUsed} | '
        'in=${result.inputTokens} | out=${result.outputTokens} | '
        'cost=\$${result.estimatedCostUsd.toStringAsFixed(6)}',
      );
    }

    return AiResult(
      text: result.text,
      modelUsed: result.modelUsed,
      wasLocalAi: false,
      tokensUsed: result.inputTokens + result.outputTokens,
      costUsd: result.estimatedCostUsd,
    );
  }
}
