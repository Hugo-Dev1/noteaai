// ============================================================
// [Test — RED phase] SummarizeNoteUseCase Unit Tests
//
// Tests that SummarizeNoteUseCase correctly delegates to the
// AIOrchestrator and returns a typed AiResult.
//
// Strategy: inject a MockOrchestrator that records arguments
// and returns controlled results. We do not re-test the routing
// logic here — that is covered in ai_orchestrator_test.dart.
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/core/constants/app_constants.dart';
import 'package:noteai/domain/entities/ai_usage.dart';
import 'package:noteai/domain/failures/failures.dart';
import 'package:noteai/domain/repositories/ai_repository.dart';
import 'package:noteai/domain/repositories/usage_repository.dart';
import 'package:noteai/domain/usecases/ai_orchestrator.dart';
import 'package:noteai/domain/usecases/summarize_note_usecase.dart';

// ── Minimal stubs ─────────────────────────────────────────────

/// AiRepository stub that returns a configurable result.
class _StubAiRepository implements AiRepository {
  String localResult;
  CloudAiResult cloudResult;
  bool shouldFailLocal;

  _StubAiRepository({
    this.localResult = 'Stub summary',
    this.shouldFailLocal = false,
    CloudAiResult? cloudResult,
  }) : cloudResult = cloudResult ??
            const CloudAiResult(
              text: 'Cloud stub summary',
              modelUsed: 'gemini-1.5-flash',
              inputTokens: 50,
              outputTokens: 30,
              estimatedCostUsd: 0.000005,
            );

  @override
  Future<String> processLocal({
    required String prompt,
    required AiTask task,
  }) async {
    if (shouldFailLocal) throw Exception('Gemma unavailable');
    return localResult;
  }

  @override
  Future<CloudAiResult> processCloud({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) async =>
      cloudResult;

  @override
  Future<List<double>> generateEmbedding(String text) async => [];
}

/// UsageRepository stub — does not block budget by default.
class _StubUsageRepository implements UsageRepository {
  bool budgetExceeded;

  _StubUsageRepository({this.budgetExceeded = false});

  @override
  Future<bool> isBudgetExceeded() async => budgetExceeded;

  @override
  Future<BudgetStatus> canUseCloudAI() async =>
      budgetExceeded ? BudgetStatus.blocked : BudgetStatus.ok;

  @override
  Future<Failure?> recordApiCall({
    required int inputTokens,
    required int outputTokens,
    required double costUsd,
  }) async =>
      null;

  @override
  Future<({AiUsage? usage, Failure? failure})> getCurrentMonthUsage() async =>
      (
        usage: AiUsage(
          id: 1,
          month: 3,
          year: 2026,
          totalInputTokens: 0,
          totalOutputTokens: 0,
          totalCostUsd: 0.0,
          requestCount: 0,
        ),
        failure: null,
      );

  @override
  Future<({List<AiUsage> history, Failure? failure})> getUsageHistory(
          int months) async =>
      (history: <AiUsage>[], failure: null);
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('SummarizeNoteUseCase', () {
    late _StubAiRepository aiRepo;
    late _StubUsageRepository usageRepo;
    late SummarizeNoteUseCase useCase;

    setUp(() {
      aiRepo = _StubAiRepository();
      usageRepo = _StubUsageRepository();
      useCase = SummarizeNoteUseCase(
        AIOrchestrator(
          aiRepository: aiRepo,
          usageRepository: usageRepo,
        ),
      );
    });

    test(
      'execute() returns AiResult with text from the orchestrator',
      () async {
        aiRepo.localResult = 'Extracted summary text';

        final result = await useCase.execute('Some note content');

        expect(result.text, equals('Extracted summary text'));
      },
    );

    test(
      'execute() delegates with AiTask.summarize',
      () async {
        // We verify the task was summarize indirectly:
        // local AI is only called for summarize/extractTasks tasks.
        // A short prompt with budget ok should hit local AI.
        const shortNote = 'A short note.';

        final result = await useCase.execute(shortNote);

        // local was used → confirms task was summarize and prompt was short
        expect(result.wasLocalAi, isTrue);
        expect(result.modelUsed, equals('gemma_nano'));
      },
    );

    test(
      'returns AiResult with wasLocalAi = true for short note content',
      () async {
        final result = await useCase.execute('Short content under 500 chars.');

        expect(result.wasLocalAi, isTrue);
      },
    );

    test(
      'returns AiResult with wasLocalAi = false for long note content',
      () async {
        final longContent = 'A' * AppConstants.localAiPromptThreshold;

        final result = await useCase.execute(longContent);

        expect(result.wasLocalAi, isFalse);
        expect(result.modelUsed, equals('gemini-1.5-flash'));
      },
    );

    test(
      'returns cloud result when local AI is unavailable',
      () async {
        aiRepo.shouldFailLocal = true;
        aiRepo.cloudResult = const CloudAiResult(
          text: 'Cloud fallback summary',
          modelUsed: 'gemini-1.5-flash',
          inputTokens: 50,
          outputTokens: 25,
          estimatedCostUsd: 0.000004,
        );

        final result = await useCase.execute('Short note');

        expect(result.text, equals('Cloud fallback summary'));
        expect(result.wasLocalAi, isFalse);
      },
    );

    test(
      'propagates exception when cloud AI also fails',
      () async {
        // Set up a cloud failure scenario via a custom AI repo
        final failingAiRepo = _FailingAiRepository();
        final failUseCase = SummarizeNoteUseCase(
          AIOrchestrator(
            aiRepository: failingAiRepo,
            usageRepository: usageRepo,
          ),
        );

        // Long prompt forces cloud path, which will throw
        final longNote = 'A' * AppConstants.localAiPromptThreshold;
        expect(
          () => failUseCase.execute(longNote),
          throwsException,
        );
      },
    );
  });
}

/// AI repo that always throws from processCloud to test error propagation.
class _FailingAiRepository implements AiRepository {
  @override
  Future<String> processLocal({
    required String prompt,
    required AiTask task,
  }) async =>
      throw Exception('Local unavailable');

  @override
  Future<CloudAiResult> processCloud({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) async =>
      throw Exception('Network error');

  @override
  Future<List<double>> generateEmbedding(String text) async => [];
}
