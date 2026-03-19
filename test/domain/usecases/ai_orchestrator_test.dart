// ============================================================
// [Test — RED phase] AIOrchestrator Unit Tests
//
// Tests the central AI routing brain. This is the most critical
// component: it decides which model handles every request and
// enforces the Budget Guardian hard cap.
//
// Strategy: manual mocks only (no Mockito). Each mock exposes
// configuration flags that individual tests flip to set up the
// desired failure / success scenario.
//
// Coverage targets:
//   1. Budget BLOCKED → routes to local AI, does NOT call cloud
//   2. Short prompt + summarize task → tries local AI first
//   3. Local AI fails → falls back to cloud AI
//   4. Long prompt (>= 500 chars) → goes directly to cloud AI
//   5. generateInsights task → always cloud AI (not eligible for local)
//   6. Cloud AI success → recordApiCall() is invoked with correct data
//   7. wasLocalAi = true when Gemma Nano handles the request
//   8. wasLocalAi = false when Gemini handles the request
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/core/constants/app_constants.dart';
import 'package:noteai/domain/entities/ai_usage.dart';
import 'package:noteai/domain/failures/failures.dart';
import 'package:noteai/domain/repositories/ai_repository.dart';
import 'package:noteai/domain/repositories/usage_repository.dart';
import 'package:noteai/domain/usecases/ai_orchestrator.dart';

// ── Manual Mocks ─────────────────────────────────────────────

class MockAiRepository implements AiRepository {
  /// When true, processLocal() throws — simulating Gemma unavailable.
  bool shouldFailLocal = false;

  /// Result returned by processCloud(). Override to customise.
  CloudAiResult cloudResult = const CloudAiResult(
    text: 'Cloud summary',
    modelUsed: 'gemini-1.5-flash',
    inputTokens: 100,
    outputTokens: 50,
    estimatedCostUsd: 0.00001,
  );

  /// Text returned by processLocal() when shouldFailLocal = false.
  String localResult = 'Local summary';

  /// Records every call to processLocal for assertion.
  int localCallCount = 0;

  /// Records every call to processCloud for assertion.
  int cloudCallCount = 0;

  @override
  Future<String> processLocal({
    required String prompt,
    required AiTask task,
  }) async {
    localCallCount++;
    if (shouldFailLocal) throw Exception('Gemma Nano unavailable on device');
    return localResult;
  }

  @override
  Future<CloudAiResult> processCloud({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) async {
    cloudCallCount++;
    return cloudResult;
  }

  @override
  Future<List<double>> generateEmbedding(String text) async =>
      [0.1, 0.2, 0.3];
}

class MockUsageRepository implements UsageRepository {
  /// Controls what isBudgetExceeded() returns.
  bool budgetExceeded = false;

  /// Recorded arguments from every recordApiCall() invocation.
  final List<({int inputTokens, int outputTokens, double costUsd})>
      recordedCalls = [];

  /// Current month usage stub — override to test budget thresholds.
  double currentMonthCostUsd = 0.0;

  @override
  Future<bool> isBudgetExceeded() async => budgetExceeded;

  @override
  Future<BudgetStatus> canUseCloudAI() async {
    if (budgetExceeded) return BudgetStatus.blocked;
    if (currentMonthCostUsd >= 8.0) return BudgetStatus.warning;
    return BudgetStatus.ok;
  }

  @override
  Future<Failure?> recordApiCall({
    required int inputTokens,
    required int outputTokens,
    required double costUsd,
  }) async {
    recordedCalls.add((
      inputTokens: inputTokens,
      outputTokens: outputTokens,
      costUsd: costUsd,
    ));
    return null;
  }

  @override
  Future<({AiUsage? usage, Failure? failure})> getCurrentMonthUsage() async {
    final usage = AiUsage(
      id: 1,
      month: DateTime.now().month,
      year: DateTime.now().year,
      totalInputTokens: 1000,
      totalOutputTokens: 500,
      totalCostUsd: currentMonthCostUsd,
      requestCount: 5,
    );
    return (usage: usage, failure: null);
  }

  @override
  Future<({List<AiUsage> history, Failure? failure})> getUsageHistory(
    int months,
  ) async {
    return (history: <AiUsage>[], failure: null);
  }
}

// ── Test Helpers ─────────────────────────────────────────────

/// A prompt shorter than AppConstants.localAiPromptThreshold (500 chars).
const String kShortPrompt = 'Short note content.';

/// A prompt >= 500 chars — forces cloud routing.
final String kLongPrompt = 'A' * AppConstants.localAiPromptThreshold;

// ── Tests ────────────────────────────────────────────────────

void main() {
  group('AIOrchestrator', () {
    late MockAiRepository mockAiRepo;
    late MockUsageRepository mockUsageRepo;
    late AIOrchestrator orchestrator;

    setUp(() {
      mockAiRepo = MockAiRepository();
      mockUsageRepo = MockUsageRepository();
      orchestrator = AIOrchestrator(
        aiRepository: mockAiRepo,
        usageRepository: mockUsageRepo,
      );
    });

    // ── Budget Guardian gate ────────────────────────────────

    group('when budget is BLOCKED', () {
      setUp(() {
        mockUsageRepo.budgetExceeded = true;
      });

      test(
        'routes to local AI and never calls cloud AI',
        () async {
          final result = await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.summarize,
          );

          expect(mockAiRepo.localCallCount, equals(1),
              reason: 'Local AI must be called once');
          expect(mockAiRepo.cloudCallCount, equals(0),
              reason: 'Cloud AI must never be called when budget is blocked');
          expect(result.wasLocalAi, isTrue);
        },
      );

      test(
        'returns result from local AI when budget is blocked',
        () async {
          mockAiRepo.localResult = 'Gemma result';

          final result = await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.summarize,
          );

          expect(result.text, equals('Gemma result'));
          expect(result.modelUsed, equals('gemma_nano'));
        },
      );

      test(
        'does not call recordApiCall when budget is blocked',
        () async {
          await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.summarize,
          );

          expect(mockUsageRepo.recordedCalls, isEmpty,
              reason: 'Usage must not be recorded for local AI calls');
        },
      );
    });

    // ── Local AI routing (eligible tasks + short prompt) ────

    group('when budget is ok and task is eligible for local AI', () {
      setUp(() {
        mockUsageRepo.budgetExceeded = false;
      });

      test(
        'short summarize prompt uses local AI first',
        () async {
          final result = await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.summarize,
          );

          expect(mockAiRepo.localCallCount, equals(1));
          expect(mockAiRepo.cloudCallCount, equals(0));
          expect(result.wasLocalAi, isTrue);
        },
      );

      test(
        'short extractTasks prompt uses local AI first',
        () async {
          final result = await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.extractTasks,
          );

          expect(mockAiRepo.localCallCount, equals(1));
          expect(mockAiRepo.cloudCallCount, equals(0));
          expect(result.wasLocalAi, isTrue);
        },
      );

      test(
        'wasLocalAi is true when Gemma Nano handles the request',
        () async {
          final result = await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.summarize,
          );

          expect(result.wasLocalAi, isTrue);
          expect(result.modelUsed, equals('gemma_nano'));
          expect(result.costUsd, equals(0.0));
          expect(result.tokensUsed, equals(0));
        },
      );

      test(
        'local AI result text is returned correctly',
        () async {
          mockAiRepo.localResult = 'Gemma summary output';

          final result = await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.summarize,
          );

          expect(result.text, equals('Gemma summary output'));
        },
      );

      // ── Fallback: local → cloud ────────────────────────────

      test(
        'falls back to cloud AI when local AI throws',
        () async {
          mockAiRepo.shouldFailLocal = true;

          final result = await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.summarize,
          );

          expect(mockAiRepo.localCallCount, equals(1),
              reason: 'Local must have been attempted');
          expect(mockAiRepo.cloudCallCount, equals(1),
              reason: 'Cloud must be called as fallback');
          expect(result.wasLocalAi, isFalse);
        },
      );

      test(
        'records API usage when falling back to cloud',
        () async {
          mockAiRepo.shouldFailLocal = true;

          await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.summarize,
          );

          expect(mockUsageRepo.recordedCalls.length, equals(1));
        },
      );
    });

    // ── Long prompt → cloud directly ────────────────────────

    group('when prompt is >= localAiPromptThreshold characters', () {
      setUp(() {
        mockUsageRepo.budgetExceeded = false;
      });

      test(
        'goes directly to cloud AI without trying local first',
        () async {
          await orchestrator.route(
            prompt: kLongPrompt,
            task: AiTask.summarize,
          );

          expect(mockAiRepo.localCallCount, equals(0),
              reason: 'Long prompts must never hit local AI');
          expect(mockAiRepo.cloudCallCount, equals(1));
        },
      );

      test(
        'wasLocalAi is false for long prompts',
        () async {
          final result = await orchestrator.route(
            prompt: kLongPrompt,
            task: AiTask.summarize,
          );

          expect(result.wasLocalAi, isFalse);
        },
      );
    });

    // ── Tasks always routed to cloud ────────────────────────

    group('when task is generateInsights', () {
      setUp(() {
        mockUsageRepo.budgetExceeded = false;
      });

      test(
        'always routes to cloud AI regardless of prompt length',
        () async {
          await orchestrator.route(
            prompt: kShortPrompt, // short prompt but complex task
            task: AiTask.generateInsights,
          );

          expect(mockAiRepo.localCallCount, equals(0),
              reason: 'generateInsights is not eligible for local AI');
          expect(mockAiRepo.cloudCallCount, equals(1));
        },
      );
    });

    group('when task is changeTone', () {
      setUp(() {
        mockUsageRepo.budgetExceeded = false;
      });

      test(
        'routes to cloud AI because changeTone is not eligible for local AI',
        () async {
          await orchestrator.route(
            prompt: kShortPrompt,
            task: AiTask.changeTone,
            params: {'tone': 'professional'},
          );

          expect(mockAiRepo.localCallCount, equals(0));
          expect(mockAiRepo.cloudCallCount, equals(1));
        },
      );
    });

    // ── Cloud AI usage recording ─────────────────────────────

    group('when cloud AI is called', () {
      setUp(() {
        mockUsageRepo.budgetExceeded = false;
        mockAiRepo.cloudResult = const CloudAiResult(
          text: 'Cloud output',
          modelUsed: 'gemini-1.5-flash',
          inputTokens: 200,
          outputTokens: 80,
          estimatedCostUsd: 0.000025,
        );
      });

      test(
        'records API usage with correct token counts after cloud call',
        () async {
          await orchestrator.route(
            prompt: kLongPrompt,
            task: AiTask.summarize,
          );

          expect(mockUsageRepo.recordedCalls.length, equals(1));
          final recorded = mockUsageRepo.recordedCalls.first;
          expect(recorded.inputTokens, equals(200));
          expect(recorded.outputTokens, equals(80));
          expect(recorded.costUsd, closeTo(0.000025, 0.000001));
        },
      );

      test(
        'wasLocalAi is false when Gemini handles the request',
        () async {
          final result = await orchestrator.route(
            prompt: kLongPrompt,
            task: AiTask.summarize,
          );

          expect(result.wasLocalAi, isFalse);
          expect(result.modelUsed, equals('gemini-1.5-flash'));
        },
      );

      test(
        'tokensUsed equals inputTokens + outputTokens from cloud result',
        () async {
          final result = await orchestrator.route(
            prompt: kLongPrompt,
            task: AiTask.summarize,
          );

          expect(result.tokensUsed, equals(200 + 80));
        },
      );

      test(
        'costUsd matches the estimatedCostUsd from cloud result',
        () async {
          final result = await orchestrator.route(
            prompt: kLongPrompt,
            task: AiTask.summarize,
          );

          expect(result.costUsd, closeTo(0.000025, 0.000001));
        },
      );

      test(
        'returns the text from the cloud result',
        () async {
          final result = await orchestrator.route(
            prompt: kLongPrompt,
            task: AiTask.summarize,
          );

          expect(result.text, equals('Cloud output'));
        },
      );
    });

    // ── Prompt threshold boundary ────────────────────────────

    group('prompt length boundary at localAiPromptThreshold', () {
      setUp(() {
        mockUsageRepo.budgetExceeded = false;
      });

      test(
        'prompt of exactly threshold - 1 chars is eligible for local AI',
        () async {
          final borderShort =
              'A' * (AppConstants.localAiPromptThreshold - 1);

          await orchestrator.route(
            prompt: borderShort,
            task: AiTask.summarize,
          );

          expect(mockAiRepo.localCallCount, equals(1));
          expect(mockAiRepo.cloudCallCount, equals(0));
        },
      );

      test(
        'prompt of exactly threshold chars is NOT eligible for local AI',
        () async {
          final borderLong = 'A' * AppConstants.localAiPromptThreshold;

          await orchestrator.route(
            prompt: borderLong,
            task: AiTask.summarize,
          );

          expect(mockAiRepo.localCallCount, equals(0));
          expect(mockAiRepo.cloudCallCount, equals(1));
        },
      );
    });
  });
}
