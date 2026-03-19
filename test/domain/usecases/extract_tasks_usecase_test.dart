// ============================================================
// [Test — RED phase] ExtractTasksUseCase Unit Tests
//
// Tests two distinct behaviors:
//   1. Delegation to AIOrchestrator with AiTask.extractTasks
//   2. JSON array parsing of the AI response
//
// The _parseTaskList() method is private but fully observable
// through execute(). We control the AI output by stubbing the
// AiRepository to return a specific string.
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/core/constants/app_constants.dart';
import 'package:noteai/domain/entities/ai_usage.dart';
import 'package:noteai/domain/failures/failures.dart';
import 'package:noteai/domain/repositories/ai_repository.dart';
import 'package:noteai/domain/repositories/usage_repository.dart';
import 'package:noteai/domain/usecases/ai_orchestrator.dart';
import 'package:noteai/domain/usecases/extract_tasks_usecase.dart';

// ── Stubs ─────────────────────────────────────────────────────

/// AI repository that returns a pre-configured local string.
/// Local AI is used for short prompts with extractTasks task.
class _StubAiRepository implements AiRepository {
  String localResult;

  _StubAiRepository({required this.localResult});

  @override
  Future<String> processLocal({
    required String prompt,
    required AiTask task,
  }) async =>
      localResult;

  @override
  Future<CloudAiResult> processCloud({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) async =>
      CloudAiResult(
        text: localResult, // reuse same result from cloud for simplicity
        modelUsed: 'gemini-1.5-flash',
        inputTokens: 50,
        outputTokens: 30,
        estimatedCostUsd: 0.000003,
      );

  @override
  Future<List<double>> generateEmbedding(String text) async => [];
}

class _StubUsageRepository implements UsageRepository {
  @override
  Future<bool> isBudgetExceeded() async => false;

  @override
  Future<BudgetStatus> canUseCloudAI() async => BudgetStatus.ok;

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

/// Builds a use-case wired to a stub that returns [aiRawResponse].
ExtractTasksUseCase _buildUseCase(String aiRawResponse) {
  final aiRepo = _StubAiRepository(localResult: aiRawResponse);
  final usageRepo = _StubUsageRepository();
  final orchestrator = AIOrchestrator(
    aiRepository: aiRepo,
    usageRepository: usageRepo,
  );
  return ExtractTasksUseCase(orchestrator);
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('ExtractTasksUseCase', () {
    // ── Empty input guard ──────────────────────────────────────

    group('empty input', () {
      test(
        'returns empty list when note content is empty string',
        () async {
          final useCase = _buildUseCase('');
          final result = await useCase.execute('');
          expect(result, isEmpty);
        },
      );

      test(
        'returns empty list when note content is only whitespace',
        () async {
          final useCase = _buildUseCase('');
          final result = await useCase.execute('   \n\t  ');
          expect(result, isEmpty);
        },
      );
    });

    // ── JSON parsing ───────────────────────────────────────────

    group('JSON array parsing', () {
      test(
        'parses well-formed JSON array into a list of strings',
        () async {
          final useCase =
              _buildUseCase('["Task one", "Task two", "Task three"]');
          final result = await useCase.execute('Any note content');
          expect(result, hasLength(3));
          expect(result[0], equals('Task one'));
          expect(result[1], equals('Task two'));
          expect(result[2], equals('Task three'));
        },
      );

      test(
        'parses two-item JSON array correctly',
        () async {
          final useCase =
              _buildUseCase('["Call Sarah about Q3 report", "Book the room"]');
          final result = await useCase.execute('Any note content');
          expect(result, hasLength(2));
          expect(result[0], equals('Call Sarah about Q3 report'));
          expect(result[1], equals('Book the room'));
        },
      );

      test(
        'returns single-element list for single-item JSON array',
        () async {
          final useCase = _buildUseCase('["Buy groceries"]');
          final result = await useCase.execute('Any note content');
          expect(result, hasLength(1));
          expect(result.first, equals('Buy groceries'));
        },
      );

      test(
        'falls back to raw text list when JSON is malformed',
        () async {
          const malformedJson = 'This is not valid JSON at all';
          final useCase = _buildUseCase(malformedJson);
          final result = await useCase.execute('Any note content');
          // Malformed JSON: the parse still splits by comma but
          // finds no array brackets, so the raw text becomes the single item
          expect(result, isNotEmpty,
              reason: 'Should never crash on malformed input');
        },
      );
    });

    // ── Orchestrator delegation ────────────────────────────────

    group('orchestrator delegation', () {
      test(
        'delegates to AIOrchestrator with AiTask.extractTasks for short content',
        () async {
          // Short content → local AI is called (extractTasks is eligible)
          // We verify by observing the AiRepository call count via a spy.
          int localCallCount = 0;
          final spyAiRepo = _SpyAiRepository(
            onLocal: () => localCallCount++,
            localResult: '["extracted task"]',
          );

          final orchestrator = AIOrchestrator(
            aiRepository: spyAiRepo,
            usageRepository: _StubUsageRepository(),
          );
          final useCase = ExtractTasksUseCase(orchestrator);

          await useCase.execute('Short note under 500 chars.');

          expect(localCallCount, equals(1),
              reason:
                  'Local AI must be called for short extractTasks prompts');
        },
      );

      test(
        'routes to cloud AI for note content >= 500 chars',
        () async {
          int cloudCallCount = 0;
          final spyAiRepo = _SpyAiRepository(
            onCloud: () => cloudCallCount++,
            localResult: '["task"]',
          );

          final orchestrator = AIOrchestrator(
            aiRepository: spyAiRepo,
            usageRepository: _StubUsageRepository(),
          );
          final useCase = ExtractTasksUseCase(orchestrator);

          // Long content forces cloud path
          final longContent = 'A' * AppConstants.localAiPromptThreshold;
          await useCase.execute(longContent);

          expect(cloudCallCount, equals(1));
        },
      );
    });
  });
}

// ── Spy AI Repository ─────────────────────────────────────────

typedef _Callback = void Function();

class _SpyAiRepository implements AiRepository {
  final _Callback? onLocal;
  final _Callback? onCloud;
  final String localResult;

  _SpyAiRepository({
    this.onLocal,
    this.onCloud,
    required this.localResult,
  });

  @override
  Future<String> processLocal({
    required String prompt,
    required AiTask task,
  }) async {
    onLocal?.call();
    return localResult;
  }

  @override
  Future<CloudAiResult> processCloud({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) async {
    onCloud?.call();
    return CloudAiResult(
      text: localResult,
      modelUsed: 'gemini-1.5-flash',
      inputTokens: 50,
      outputTokens: 30,
      estimatedCostUsd: 0.000003,
    );
  }

  @override
  Future<List<double>> generateEmbedding(String text) async => [];
}
