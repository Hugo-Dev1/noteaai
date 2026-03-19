// ============================================================
// [Test — RED phase] UsageRepositoryImpl Unit Tests
//
// Tests the Budget Guardian repository implementation with a
// manual mock of IsarDataSource — no real Isar DB is touched.
//
// Coverage:
//   1. isBudgetExceeded() → false when totalCostUsd < $10
//   2. isBudgetExceeded() → true when totalCostUsd >= $10
//   3. recordApiCall() accumulates tokens and cost correctly
//   4. getCurrentMonthUsage() creates a fresh record when none exists
//   5. getCurrentMonthUsage() returns existing record when present
//   6. getUsageHistory() returns mapped entities
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:noteai/core/constants/app_constants.dart';
import 'package:noteai/data/datasources/local/isar_datasource.dart';
import 'package:noteai/data/models/ai_usage_model.dart';
import 'package:noteai/data/models/note_model.dart';
import 'package:noteai/data/repositories/usage_repository_impl.dart';

// ── Manual mock: IsarDataSource ───────────────────────────────

class MockIsarDataSource implements IsarDataSource {
  /// Pre-configure the usage model to return (null = no existing record).
  AiUsageModel? storedUsageModel;

  /// All models that have been passed to saveUsage().
  final List<AiUsageModel> savedUsageModels = [];

  /// Cost to return when storedUsageModel is not null.
  double storedCostUsd;

  MockIsarDataSource({this.storedCostUsd = 0.0});

  // ── AI Usage ──────────────────────────────────────────────

  @override
  Future<AiUsageModel?> getUsageByMonth(int month, int year) async {
    return storedUsageModel;
  }

  @override
  Future<AiUsageModel> saveUsage(AiUsageModel model) async {
    // Simulate Isar assigning an autoincrement id
    if (model.id == Isar.autoIncrement || model.id == 0) {
      model.id = savedUsageModels.length + 1;
    }
    savedUsageModels.add(model);
    storedUsageModel = model; // simulate persistence
    return model;
  }

  @override
  Future<List<AiUsageModel>> getUsageHistory(int count) async {
    return storedUsageModel != null ? [storedUsageModel!] : [];
  }

  // ── Note operations (not used by UsageRepositoryImpl) ─────

  @override
  Future<List<NoteModel>> getAllNotes() async => [];

  @override
  Future<NoteModel?> getNoteById(int id) async => null;

  @override
  Future<NoteModel> saveNote(NoteModel model) async => model;

  @override
  Future<void> deleteNote(int id) async {}

  @override
  Future<List<NoteModel>> getNotesByCategory(String category) async => [];
}

/// Creates an [AiUsageModel] with pre-configured values.
AiUsageModel _buildModel({
  int id = 1,
  int month = 3,
  int year = 2026,
  int totalInputTokens = 0,
  int totalOutputTokens = 0,
  double totalCostUsd = 0.0,
  int requestCount = 0,
}) {
  return AiUsageModel()
    ..id = id
    ..month = month
    ..year = year
    ..totalInputTokens = totalInputTokens
    ..totalOutputTokens = totalOutputTokens
    ..totalCostUsd = totalCostUsd
    ..requestCount = requestCount;
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('UsageRepositoryImpl', () {
    late MockIsarDataSource mockDataSource;
    late UsageRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockIsarDataSource();
      repository = UsageRepositoryImpl(mockDataSource);
    });

    // ── isBudgetExceeded() ────────────────────────────────────

    group('isBudgetExceeded()', () {
      test(
        'returns false when no usage record exists (fail-safe: assume ok)',
        () async {
          // No stored model → getUsageByMonth returns null
          // Repository creates a fresh record with 0.0 cost
          mockDataSource.storedUsageModel = null;

          final result = await repository.isBudgetExceeded();

          expect(result, isFalse,
              reason:
                  'When no usage record exists, budget must not be blocked');
        },
      );

      test(
        'returns false when totalCostUsd is below the monthly limit',
        () async {
          mockDataSource.storedUsageModel =
              _buildModel(totalCostUsd: 5.00);

          final result = await repository.isBudgetExceeded();

          expect(result, isFalse);
        },
      );

      test(
        'returns false when totalCostUsd is at the warning threshold (\$8)',
        () async {
          mockDataSource.storedUsageModel =
              _buildModel(totalCostUsd: AppConstants.budgetWarningThresholdUsd);

          final result = await repository.isBudgetExceeded();

          // Warning does not block usage — only the hard cap does
          expect(result, isFalse);
        },
      );

      test(
        'returns false when totalCostUsd is just below the hard cap',
        () async {
          mockDataSource.storedUsageModel =
              _buildModel(totalCostUsd: 9.999);

          final result = await repository.isBudgetExceeded();

          expect(result, isFalse);
        },
      );

      test(
        'returns true when totalCostUsd equals the monthly limit',
        () async {
          mockDataSource.storedUsageModel = _buildModel(
            totalCostUsd: AppConstants.monthlyBudgetLimitUsd,
          );

          final result = await repository.isBudgetExceeded();

          expect(result, isTrue);
        },
      );

      test(
        'returns true when totalCostUsd exceeds the monthly limit',
        () async {
          mockDataSource.storedUsageModel =
              _buildModel(totalCostUsd: 15.00);

          final result = await repository.isBudgetExceeded();

          expect(result, isTrue);
        },
      );
    });

    // ── getCurrentMonthUsage() ────────────────────────────────

    group('getCurrentMonthUsage()', () {
      test(
        'returns the existing usage record when one exists for this month',
        () async {
          mockDataSource.storedUsageModel = _buildModel(
            month: DateTime.now().month,
            year: DateTime.now().year,
            totalCostUsd: 3.75,
            requestCount: 5,
          );

          final result = await repository.getCurrentMonthUsage();

          expect(result.failure, isNull);
          expect(result.usage, isNotNull);
          expect(result.usage!.totalCostUsd, closeTo(3.75, 0.001));
          expect(result.usage!.requestCount, equals(5));
        },
      );

      test(
        'creates a new record with zero cost when none exists',
        () async {
          mockDataSource.storedUsageModel = null;

          final result = await repository.getCurrentMonthUsage();

          expect(result.failure, isNull);
          expect(result.usage, isNotNull);
          expect(result.usage!.totalCostUsd, equals(0.0));
          expect(result.usage!.requestCount, equals(0));
        },
      );

      test(
        'new record has the correct month and year',
        () async {
          mockDataSource.storedUsageModel = null;
          final now = DateTime.now();

          final result = await repository.getCurrentMonthUsage();

          expect(result.usage!.month, equals(now.month));
          expect(result.usage!.year, equals(now.year));
        },
      );

      test(
        'persists the new record when none existed',
        () async {
          mockDataSource.storedUsageModel = null;

          await repository.getCurrentMonthUsage();

          expect(mockDataSource.savedUsageModels.length, equals(1),
              reason: 'A new record must be saved to the datasource');
        },
      );
    });

    // ── recordApiCall() ───────────────────────────────────────

    group('recordApiCall()', () {
      test(
        'returns null failure on success',
        () async {
          mockDataSource.storedUsageModel = null;

          final failure = await repository.recordApiCall(
            inputTokens: 100,
            outputTokens: 50,
            costUsd: 0.00001,
          );

          expect(failure, isNull);
        },
      );

      test(
        'accumulates tokens and cost into the existing record',
        () async {
          // Pre-existing record with some usage
          mockDataSource.storedUsageModel = _buildModel(
            month: DateTime.now().month,
            year: DateTime.now().year,
            totalInputTokens: 500,
            totalOutputTokens: 200,
            totalCostUsd: 0.0001,
            requestCount: 2,
          );

          await repository.recordApiCall(
            inputTokens: 100,
            outputTokens: 50,
            costUsd: 0.00001,
          );

          // The last saved model should have accumulated counts
          final saved = mockDataSource.savedUsageModels.last;
          expect(saved.totalInputTokens, equals(600));
          expect(saved.totalOutputTokens, equals(250));
          expect(saved.requestCount, equals(3));
          expect(saved.totalCostUsd, closeTo(0.00011, 0.000001));
        },
      );

      test(
        'increments requestCount by 1 per call',
        () async {
          mockDataSource.storedUsageModel = _buildModel(requestCount: 0);

          await repository.recordApiCall(
            inputTokens: 100,
            outputTokens: 50,
            costUsd: 0.00001,
          );

          final saved = mockDataSource.savedUsageModels.last;
          expect(saved.requestCount, equals(1));
        },
      );

      test(
        'creates a new record and records usage when no previous record exists',
        () async {
          mockDataSource.storedUsageModel = null;

          await repository.recordApiCall(
            inputTokens: 200,
            outputTokens: 80,
            costUsd: 0.000025,
          );

          expect(mockDataSource.savedUsageModels.length, equals(1));
          final saved = mockDataSource.savedUsageModels.first;
          expect(saved.totalInputTokens, equals(200));
          expect(saved.totalOutputTokens, equals(80));
          expect(saved.totalCostUsd, closeTo(0.000025, 0.000001));
        },
      );
    });

    // ── getUsageHistory() ─────────────────────────────────────

    group('getUsageHistory()', () {
      test(
        'returns an empty history when no usage models exist',
        () async {
          mockDataSource.storedUsageModel = null;

          final result = await repository.getUsageHistory(6);

          expect(result.failure, isNull);
          expect(result.history, isEmpty);
        },
      );

      test(
        'returns mapped AiUsage entities when records exist',
        () async {
          mockDataSource.storedUsageModel = _buildModel(
            totalCostUsd: 2.5,
            requestCount: 10,
          );

          final result = await repository.getUsageHistory(6);

          expect(result.failure, isNull);
          expect(result.history.length, equals(1));
          expect(result.history.first.totalCostUsd, closeTo(2.5, 0.001));
          expect(result.history.first.requestCount, equals(10));
        },
      );
    });
  });
}
