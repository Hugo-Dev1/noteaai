// ============================================================
// [Test — RED phase] AiUsage Entity Unit Tests
//
// Tests the pure domain entity AiUsage.
//
// Coverage:
//   1. isBudgetExceeded() returns false below limit
//   2. isBudgetExceeded() returns true at or above limit
//   3. copyWith() updates fields correctly
//   4. Equality is id-based
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/core/constants/app_constants.dart';
import 'package:noteai/domain/entities/ai_usage.dart';

// ── Helper ────────────────────────────────────────────────────

AiUsage _buildUsage({
  int id = 1,
  int month = 3,
  int year = 2026,
  int totalInputTokens = 1000,
  int totalOutputTokens = 500,
  double totalCostUsd = 0.0,
  int requestCount = 5,
}) {
  return AiUsage(
    id: id,
    month: month,
    year: year,
    totalInputTokens: totalInputTokens,
    totalOutputTokens: totalOutputTokens,
    totalCostUsd: totalCostUsd,
    requestCount: requestCount,
  );
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('AiUsage entity', () {
    // ── isBudgetExceeded() ────────────────────────────────────

    group('isBudgetExceeded()', () {
      test(
        'returns false when totalCostUsd is 0.0',
        () {
          final usage = _buildUsage(totalCostUsd: 0.0);
          expect(
            usage.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd),
            isFalse,
          );
        },
      );

      test(
        'returns false when totalCostUsd is well below the limit',
        () {
          final usage = _buildUsage(totalCostUsd: 3.50);
          expect(
            usage.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd),
            isFalse,
          );
        },
      );

      test(
        'returns false just below the hard cap (\$9.999)',
        () {
          final usage = _buildUsage(totalCostUsd: 9.999);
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
          final usage = _buildUsage(totalCostUsd: 15.00);
          expect(
            usage.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd),
            isTrue,
          );
        },
      );

      test(
        'works with a custom limit (not just the app constant)',
        () {
          final usage = _buildUsage(totalCostUsd: 5.0);
          // Custom limit of $5 — should be exceeded
          expect(usage.isBudgetExceeded(5.0), isTrue);
          // Custom limit of $6 — should NOT be exceeded
          expect(usage.isBudgetExceeded(6.0), isFalse);
        },
      );
    });

    // ── copyWith() ────────────────────────────────────────────

    group('copyWith()', () {
      test(
        'returns a new AiUsage with updated totalCostUsd',
        () {
          final original = _buildUsage(totalCostUsd: 2.0);
          final updated = original.copyWith(totalCostUsd: 5.5);

          expect(updated.totalCostUsd, closeTo(5.5, 0.001));
        },
      );

      test(
        'preserves unchanged fields after copyWith',
        () {
          final original = _buildUsage(
            requestCount: 10,
            totalInputTokens: 5000,
          );
          final updated = original.copyWith(totalCostUsd: 1.0);

          expect(updated.requestCount, equals(10));
          expect(updated.totalInputTokens, equals(5000));
          expect(updated.id, equals(original.id));
        },
      );

      test(
        'updates requestCount correctly',
        () {
          final original = _buildUsage(requestCount: 3);
          final updated = original.copyWith(requestCount: 10);

          expect(updated.requestCount, equals(10));
        },
      );

      test(
        'does not mutate the original instance',
        () {
          final original = _buildUsage(totalCostUsd: 1.0);
          original.copyWith(totalCostUsd: 99.0);

          expect(original.totalCostUsd, closeTo(1.0, 0.001),
              reason: 'copyWith() must not mutate the original');
        },
      );
    });

    // ── Equality & hashCode ───────────────────────────────────

    group('equality', () {
      test(
        'two AiUsage records with same id are equal',
        () {
          final usage1 = _buildUsage(id: 7, totalCostUsd: 1.0);
          final usage2 = _buildUsage(id: 7, totalCostUsd: 9.5);

          expect(usage1, equals(usage2));
        },
      );

      test(
        'two AiUsage records with different ids are not equal',
        () {
          final usage1 = _buildUsage(id: 1);
          final usage2 = _buildUsage(id: 2);

          expect(usage1, isNot(equals(usage2)));
        },
      );

      test(
        'hashCode matches for same id',
        () {
          final usage1 = _buildUsage(id: 10, totalCostUsd: 0.5);
          final usage2 = _buildUsage(id: 10, totalCostUsd: 8.0);

          expect(usage1.hashCode, equals(usage2.hashCode));
        },
      );
    });

    // ── Field validation ──────────────────────────────────────

    group('field values', () {
      test(
        'stores month and year correctly',
        () {
          final usage = _buildUsage(month: 12, year: 2025);
          expect(usage.month, equals(12));
          expect(usage.year, equals(2025));
        },
      );

      test(
        'stores token counts correctly',
        () {
          final usage = _buildUsage(
            totalInputTokens: 100000,
            totalOutputTokens: 50000,
          );
          expect(usage.totalInputTokens, equals(100000));
          expect(usage.totalOutputTokens, equals(50000));
        },
      );
    });
  });
}
