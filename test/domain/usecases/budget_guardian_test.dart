// ============================================================
// [Test — RED phase] Budget Guardian Unit Tests
//
// Tests the UsageRepository contract from the domain layer
// perspective: canUseCloudAI() threshold logic, recordUsage()
// storage, and getCurrentMonthSpend() aggregation.
//
// Since UsageRepository is an abstract interface, we test the
// logic via a concrete spy/stub that captures interactions —
// the same pattern used when testing its consumers.
//
// This file also tests AiUsage.isBudgetExceeded() because it
// is the domain rule driving the BudgetStatus decisions.
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/core/constants/app_constants.dart';
import 'package:noteai/domain/entities/ai_usage.dart';
import 'package:noteai/domain/failures/failures.dart';
import 'package:noteai/domain/repositories/usage_repository.dart';

// ── Manual stub for UsageRepository ──────────────────────────
//
// This stub allows us to test the BudgetStatus computation that
// depends on UsageRepository without involving Isar.

class StubUsageRepository implements UsageRepository {
  /// The pre-configured spend to return from getCurrentMonthUsage().
  double stubCostUsd;

  StubUsageRepository({required this.stubCostUsd});

  final List<({int inputTokens, int outputTokens, double costUsd})>
      recordedCalls = [];

  @override
  Future<bool> isBudgetExceeded() async {
    final result = await getCurrentMonthUsage();
    if (result.failure != null || result.usage == null) return false;
    return result.usage!.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd);
  }

  @override
  Future<BudgetStatus> canUseCloudAI() async {
    if (stubCostUsd >= AppConstants.monthlyBudgetLimitUsd) {
      return BudgetStatus.blocked;
    }
    if (stubCostUsd >= AppConstants.budgetWarningThresholdUsd) {
      return BudgetStatus.warning;
    }
    return BudgetStatus.ok;
  }

  @override
  Future<({AiUsage? usage, Failure? failure})> getCurrentMonthUsage() async {
    final usage = AiUsage(
      id: 1,
      month: DateTime.now().month,
      year: DateTime.now().year,
      totalInputTokens: 0,
      totalOutputTokens: 0,
      totalCostUsd: stubCostUsd,
      requestCount: 0,
    );
    return (usage: usage, failure: null);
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
  Future<({List<AiUsage> history, Failure? failure})> getUsageHistory(
    int months,
  ) async {
    return (history: <AiUsage>[], failure: null);
  }
}

// ── Helper: build an AiUsage with a given totalCostUsd ────────

AiUsage _buildUsage({required double totalCostUsd}) {
  return AiUsage(
    id: 1,
    month: 3,
    year: 2026,
    totalInputTokens: 1000,
    totalOutputTokens: 500,
    totalCostUsd: totalCostUsd,
    requestCount: 10,
  );
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('Budget Guardian — AiUsage.isBudgetExceeded()', () {
    test(
      'returns false when totalCostUsd is below the monthly limit',
      () {
        final usage = _buildUsage(totalCostUsd: 5.00);
        expect(
          usage.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd),
          isFalse,
        );
      },
    );

    test(
      'returns false when totalCostUsd is just below the limit',
      () {
        // $0.001 below the $10.00 limit
        final usage =
            _buildUsage(totalCostUsd: AppConstants.monthlyBudgetLimitUsd - 0.001);
        expect(
          usage.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd),
          isFalse,
        );
      },
    );

    test(
      'returns true when totalCostUsd equals the monthly limit exactly',
      () {
        final usage =
            _buildUsage(totalCostUsd: AppConstants.monthlyBudgetLimitUsd);
        expect(
          usage.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd),
          isTrue,
        );
      },
    );

    test(
      'returns true when totalCostUsd exceeds the monthly limit',
      () {
        final usage =
            _buildUsage(totalCostUsd: AppConstants.monthlyBudgetLimitUsd + 1.0);
        expect(
          usage.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd),
          isTrue,
        );
      },
    );
  });

  // ── UsageRepository stub — isBudgetExceeded() ────────────────

  group('Budget Guardian — UsageRepository.isBudgetExceeded()', () {
    test(
      'returns false (ok) when monthly spend is below warning threshold',
      () async {
        // $4.00 is well below the $8.00 warning threshold
        final repo = StubUsageRepository(stubCostUsd: 4.00);
        final exceeded = await repo.isBudgetExceeded();
        expect(exceeded, isFalse);
      },
    );

    test(
      'returns false when monthly spend is at the warning threshold',
      () async {
        // $8.00 = warning but NOT yet blocked
        final repo = StubUsageRepository(
          stubCostUsd: AppConstants.budgetWarningThresholdUsd,
        );
        final exceeded = await repo.isBudgetExceeded();
        expect(exceeded, isFalse,
            reason: 'Warning threshold does not block usage');
      },
    );

    test(
      'returns false when monthly spend is between warning and limit',
      () async {
        // $9.50 = past warning but not yet at hard cap
        final repo = StubUsageRepository(stubCostUsd: 9.50);
        final exceeded = await repo.isBudgetExceeded();
        expect(exceeded, isFalse);
      },
    );

    test(
      'returns true when monthly spend reaches the hard cap',
      () async {
        final repo = StubUsageRepository(
          stubCostUsd: AppConstants.monthlyBudgetLimitUsd,
        );
        final exceeded = await repo.isBudgetExceeded();
        expect(exceeded, isTrue);
      },
    );

    test(
      'returns true when monthly spend exceeds the hard cap',
      () async {
        final repo = StubUsageRepository(stubCostUsd: 12.50);
        final exceeded = await repo.isBudgetExceeded();
        expect(exceeded, isTrue);
      },
    );
  });

  // ── Budget status thresholds mapped to BudgetStatus enum ─────

  group('BudgetStatus classification from spend amount', () {
    BudgetStatus _classify(double spentUsd) {
      if (spentUsd >= AppConstants.monthlyBudgetLimitUsd) {
        return BudgetStatus.blocked;
      }
      if (spentUsd >= AppConstants.budgetWarningThresholdUsd) {
        return BudgetStatus.warning;
      }
      return BudgetStatus.ok;
    }

    test(
      r'spend < $8 maps to BudgetStatus.ok',
      () {
        expect(_classify(3.50), equals(BudgetStatus.ok));
      },
    );

    test(
      r'spend == $8 maps to BudgetStatus.warning',
      () {
        expect(
          _classify(AppConstants.budgetWarningThresholdUsd),
          equals(BudgetStatus.warning),
        );
      },
    );

    test(
      r'spend between $8 and $10 maps to BudgetStatus.warning',
      () {
        expect(_classify(9.00), equals(BudgetStatus.warning));
      },
    );

    test(
      r'spend == $10 maps to BudgetStatus.blocked',
      () {
        expect(
          _classify(AppConstants.monthlyBudgetLimitUsd),
          equals(BudgetStatus.blocked),
        );
      },
    );

    test(
      r'spend > $10 maps to BudgetStatus.blocked',
      () {
        expect(_classify(15.00), equals(BudgetStatus.blocked));
      },
    );
  });

  // ── recordApiCall() stores data correctly ────────────────────

  group('UsageRepository.recordApiCall()', () {
    test(
      'stores the correct token counts and cost for a single call',
      () async {
        final repo = StubUsageRepository(stubCostUsd: 0.0);

        await repo.recordApiCall(
          inputTokens: 1000,
          outputTokens: 250,
          costUsd: 0.000125,
        );

        expect(repo.recordedCalls.length, equals(1));
        final call = repo.recordedCalls.first;
        expect(call.inputTokens, equals(1000));
        expect(call.outputTokens, equals(250));
        expect(call.costUsd, closeTo(0.000125, 0.0000001));
      },
    );

    test(
      'accumulates multiple calls independently',
      () async {
        final repo = StubUsageRepository(stubCostUsd: 0.0);

        await repo.recordApiCall(
            inputTokens: 100, outputTokens: 50, costUsd: 0.00001);
        await repo.recordApiCall(
            inputTokens: 200, outputTokens: 80, costUsd: 0.00002);
        await repo.recordApiCall(
            inputTokens: 300, outputTokens: 120, costUsd: 0.00003);

        expect(repo.recordedCalls.length, equals(3));
      },
    );
  });

  // ── getCurrentMonthUsage() ────────────────────────────────────

  group('UsageRepository.getCurrentMonthUsage()', () {
    test(
      'returns the current month spend',
      () async {
        final repo = StubUsageRepository(stubCostUsd: 3.75);

        final result = await repo.getCurrentMonthUsage();

        expect(result.failure, isNull);
        expect(result.usage, isNotNull);
        expect(result.usage!.totalCostUsd, closeTo(3.75, 0.001));
      },
    );

    test(
      'returned usage has the correct month and year',
      () async {
        final repo = StubUsageRepository(stubCostUsd: 0.0);
        final now = DateTime.now();

        final result = await repo.getCurrentMonthUsage();

        expect(result.usage!.month, equals(now.month));
        expect(result.usage!.year, equals(now.year));
      },
    );
  });
}
