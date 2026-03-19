// ============================================================
// [Test — RED phase] TokenCalculator Unit Tests
//
// Pure static utility — no mocks needed.
//
// Coverage:
//   1. estimateTokens() edge cases and boundary values
//   2. calculateCost() for both gemini-1.5-pro and gemini-1.5-flash
//   3. formatCost() display formatting
//   4. remainingBudget() computation
//   5. budgetUsagePercent() clamping
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/core/constants/api_constants.dart';
import 'package:noteai/core/constants/app_constants.dart';
import 'package:noteai/core/utils/token_calculator.dart';

void main() {
  group('TokenCalculator', () {
    // ── estimateTokens() ────────────────────────────────────────

    group('estimateTokens()', () {
      test(
        'returns 0 for an empty string',
        () {
          expect(TokenCalculator.estimateTokens(''), equals(0));
        },
      );

      test(
        'returns 1 for a 1-character string (ceil(1/4) = 1)',
        () {
          expect(TokenCalculator.estimateTokens('a'), equals(1));
        },
      );

      test(
        'returns 2 for a 5-character string (ceil(5/4) = 2)',
        () {
          expect(TokenCalculator.estimateTokens('hello'), equals(2));
        },
      );

      test(
        'returns 1 for exactly 4 characters (ceil(4/4) = 1)',
        () {
          expect(TokenCalculator.estimateTokens('abcd'), equals(1));
        },
      );

      test(
        'returns 100 for a 400-character string (ceil(400/4) = 100)',
        () {
          final text = 'A' * 400;
          expect(TokenCalculator.estimateTokens(text), equals(100));
        },
      );

      test(
        'returns 125 for a 500-character string (ceil(500/4) = 125)',
        () {
          final text = 'B' * 500;
          expect(TokenCalculator.estimateTokens(text), equals(125));
        },
      );

      test(
        'uses ceiling division — 5 chars yields 2 not 1',
        () {
          // 5/4 = 1.25 → ceil = 2
          expect(TokenCalculator.estimateTokens('12345'), equals(2));
        },
      );
    });

    // ── calculateCost() — Flash model ───────────────────────────

    group('calculateCost() — gemini-1.5-flash', () {
      // Flash pricing: $0.075/1M input, $0.30/1M output
      // 1M input tokens = $0.075
      // 1M output tokens = $0.30

      test(
        'returns correct cost for 1,000,000 input + 1,000,000 output tokens',
        () {
          const expectedCost = 0.075 + 0.30; // = $0.375

          final cost = TokenCalculator.calculateCost(
            model: ApiConstants.geminiFlashModel,
            inputTokens: 1000000,
            outputTokens: 1000000,
          );

          expect(cost, closeTo(expectedCost, 0.000001));
        },
      );

      test(
        'returns 0 cost for zero tokens',
        () {
          final cost = TokenCalculator.calculateCost(
            model: ApiConstants.geminiFlashModel,
            inputTokens: 0,
            outputTokens: 0,
          );

          expect(cost, equals(0.0));
        },
      );

      test(
        'returns correct cost for small token counts',
        () {
          // 100 input tokens at Flash pricing:
          // (100 / 1_000_000) * 0.075 = 0.0000075
          // 50 output tokens:
          // (50 / 1_000_000) * 0.30 = 0.000015
          // Total = 0.0000225
          final cost = TokenCalculator.calculateCost(
            model: ApiConstants.geminiFlashModel,
            inputTokens: 100,
            outputTokens: 50,
          );

          expect(cost, closeTo(0.0000225, 0.00000001));
        },
      );
    });

    // ── calculateCost() — Pro model ─────────────────────────────

    group('calculateCost() — gemini-1.5-pro', () {
      // Pro pricing: $1.25/1M input, $5.00/1M output

      test(
        'returns correct cost for 1,000,000 input + 1,000,000 output tokens',
        () {
          const expectedCost = 1.25 + 5.00; // = $6.25

          final cost = TokenCalculator.calculateCost(
            model: ApiConstants.geminiProModel,
            inputTokens: 1000000,
            outputTokens: 1000000,
          );

          expect(cost, closeTo(expectedCost, 0.000001));
        },
      );

      test(
        'returns correct cost for small token counts with Pro pricing',
        () {
          // 100 input at Pro: (100/1_000_000)*1.25 = 0.000125
          // 50 output at Pro:  (50/1_000_000)*5.00 = 0.00025
          // Total = 0.000375
          final cost = TokenCalculator.calculateCost(
            model: ApiConstants.geminiProModel,
            inputTokens: 100,
            outputTokens: 50,
          );

          expect(cost, closeTo(0.000375, 0.0000001));
        },
      );

      test(
        'Pro cost is always greater than Flash cost for same token counts',
        () {
          const inputTokens = 10000;
          const outputTokens = 5000;

          final flashCost = TokenCalculator.calculateCost(
            model: ApiConstants.geminiFlashModel,
            inputTokens: inputTokens,
            outputTokens: outputTokens,
          );

          final proCost = TokenCalculator.calculateCost(
            model: ApiConstants.geminiProModel,
            inputTokens: inputTokens,
            outputTokens: outputTokens,
          );

          expect(proCost, greaterThan(flashCost));
        },
      );
    });

    // ── formatCost() ────────────────────────────────────────────

    group('formatCost()', () {
      test(
        'formats cost below \$0.001 as "<\$0.001"',
        () {
          expect(TokenCalculator.formatCost(0.0000001), equals(r'<$0.001'));
        },
      );

      test(
        'formats cost of exactly 0.0 as "<\$0.001"',
        () {
          expect(TokenCalculator.formatCost(0.0), equals(r'<$0.001'));
        },
      );

      test(
        'formats cost of 0.0005 as "<\$0.001" (below threshold)',
        () {
          expect(TokenCalculator.formatCost(0.0005), equals(r'<$0.001'));
        },
      );

      test(
        'formats cost of exactly 0.001 as "\$0.0010"',
        () {
          expect(TokenCalculator.formatCost(0.001), equals(r'$0.0010'));
        },
      );

      test(
        'formats cost of 0.0050 as "\$0.0050"',
        () {
          expect(TokenCalculator.formatCost(0.0050), equals(r'$0.0050'));
        },
      );

      test(
        'formats cost of 1.2345 as "\$1.2345"',
        () {
          expect(TokenCalculator.formatCost(1.2345), equals(r'$1.2345'));
        },
      );

      test(
        'rounds to 4 decimal places',
        () {
          // 0.00125 → $0.0013 (rounded at 4th decimal)
          expect(TokenCalculator.formatCost(0.00125), equals(r'$0.0013'));
        },
      );
    });

    // ── remainingBudget() ───────────────────────────────────────

    group('remainingBudget()', () {
      test(
        'returns full budget when nothing has been spent',
        () {
          expect(
            TokenCalculator.remainingBudget(0.0),
            closeTo(AppConstants.monthlyBudgetLimitUsd, 0.001),
          );
        },
      );

      test(
        'returns correct remaining when partially spent',
        () {
          expect(
            TokenCalculator.remainingBudget(3.50),
            closeTo(6.50, 0.001),
          );
        },
      );

      test(
        'returns 0.0 when budget is fully spent',
        () {
          expect(
            TokenCalculator.remainingBudget(AppConstants.monthlyBudgetLimitUsd),
            equals(0.0),
          );
        },
      );

      test(
        'returns 0.0 when spend exceeds limit (never goes negative)',
        () {
          expect(
            TokenCalculator.remainingBudget(15.00),
            equals(0.0),
          );
        },
      );
    });

    // ── budgetUsagePercent() ─────────────────────────────────────

    group('budgetUsagePercent()', () {
      test(
        'returns 0.0 when nothing has been spent',
        () {
          expect(TokenCalculator.budgetUsagePercent(0.0), equals(0.0));
        },
      );

      test(
        'returns 50.0 when half the budget is spent',
        () {
          expect(
            TokenCalculator.budgetUsagePercent(
              AppConstants.monthlyBudgetLimitUsd / 2,
            ),
            closeTo(50.0, 0.001),
          );
        },
      );

      test(
        'returns 100.0 when budget is fully spent',
        () {
          expect(
            TokenCalculator.budgetUsagePercent(
                AppConstants.monthlyBudgetLimitUsd),
            closeTo(100.0, 0.001),
          );
        },
      );

      test(
        'clamps to 100.0 when spend exceeds the limit',
        () {
          expect(
            TokenCalculator.budgetUsagePercent(999.0),
            equals(100.0),
          );
        },
      );

      test(
        'clamps to 0.0 for negative spend (defensive)',
        () {
          expect(
            TokenCalculator.budgetUsagePercent(-5.0),
            equals(0.0),
          );
        },
      );

      test(
        'returns 80.0 for \$8 spent on \$10 budget',
        () {
          expect(
            TokenCalculator.budgetUsagePercent(
              AppConstants.budgetWarningThresholdUsd,
            ),
            closeTo(80.0, 0.001),
          );
        },
      );
    });
  });
}
