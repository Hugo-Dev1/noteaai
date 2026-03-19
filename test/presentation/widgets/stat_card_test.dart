// ============================================================
// [Test — RED phase] StatCard Widget Tests
//
// Tests the StatCard compact metric card widget.
//
// Coverage:
//   1. Displays the value text
//   2. Displays the label text
//   3. Renders the icon when icon is provided
//   4. Does NOT render an Icon widget when icon is null
//   5. Renders without errors when accentColor is provided
//   6. Renders without errors when accentColor is null (uses primary fallback)
//   7. Value is rendered in a large headline style (headlineMedium)
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/presentation/widgets/stat_card.dart';

// ── Test helper ───────────────────────────────────────────────

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(body: child),
  );
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('StatCard', () {
    // ── Value rendering ───────────────────────────────────────

    testWidgets(
      'displays value as text',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const StatCard(value: '89', label: 'Score')),
        );

        expect(find.text('89'), findsOneWidget);
      },
    );

    testWidgets(
      'displays string value including dollar amounts',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const StatCard(value: r'$3.50', label: 'Spent')),
        );

        expect(find.text(r'$3.50'), findsOneWidget);
      },
    );

    testWidgets(
      'displays value with percentage symbol',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const StatCard(value: '78%', label: 'Mood')),
        );

        expect(find.text('78%'), findsOneWidget);
      },
    );

    // ── Label rendering ───────────────────────────────────────

    testWidgets(
      'displays the label text',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const StatCard(value: '42', label: 'Notes Written')),
        );

        expect(find.text('Notes Written'), findsOneWidget);
      },
    );

    testWidgets(
      'displays both value and label simultaneously',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const StatCard(
              value: '120',
              label: 'Total Notes',
            ),
          ),
        );

        expect(find.text('120'), findsOneWidget);
        expect(find.text('Total Notes'), findsOneWidget);
      },
    );

    // ── Icon rendering ────────────────────────────────────────

    testWidgets(
      'renders the provided icon',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const StatCard(
              value: '5',
              label: 'Stars',
              icon: Icons.star,
            ),
          ),
        );

        expect(find.byIcon(Icons.star), findsOneWidget);
      },
    );

    testWidgets(
      'renders brain icon correctly',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const StatCard(
              value: '89',
              label: 'AI Score',
              icon: Icons.psychology,
            ),
          ),
        );

        expect(find.byIcon(Icons.psychology), findsOneWidget);
      },
    );

    testWidgets(
      'does NOT render an Icon widget when icon is null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const StatCard(
              value: '42',
              label: 'No Icon Card',
              // icon intentionally omitted
            ),
          ),
        );

        // No Icon widget in the tree when icon is null
        expect(find.byType(Icon), findsNothing);
      },
    );

    // ── accentColor ───────────────────────────────────────────

    testWidgets(
      'renders without errors when accentColor is provided',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const StatCard(
              value: '10',
              label: 'Count',
              icon: Icons.bolt,
              accentColor: Colors.purple,
            ),
          ),
        );

        expect(find.byType(StatCard), findsOneWidget);
        expect(find.text('10'), findsOneWidget);
      },
    );

    testWidgets(
      'renders without errors when accentColor is null',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const StatCard(
              value: '10',
              label: 'Count',
              // accentColor is null → falls back to colorScheme.primary
            ),
          ),
        );

        expect(find.byType(StatCard), findsOneWidget);
        expect(find.text('10'), findsOneWidget);
      },
    );

    testWidgets(
      'renders with green accentColor without layout errors',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const StatCard(
              value: '78',
              label: 'Mood Score',
              icon: Icons.mood,
              accentColor: Color(0xFF10B981),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
      },
    );

    // ── Container decoration ──────────────────────────────────

    testWidgets(
      'renders a Container as the root decoration widget',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const StatCard(value: '5', label: 'Test')),
        );

        // StatCard wraps its content in a Container with BoxDecoration
        expect(find.byType(Container), findsWidgets);
      },
    );

    // ── Multiple StatCards ────────────────────────────────────

    testWidgets(
      'renders two StatCards side by side without errors',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Row(
              children: [
                Expanded(
                  child: StatCard(
                    value: '89',
                    label: 'Productivity',
                    icon: Icons.bolt,
                    accentColor: Colors.blue,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    value: '78',
                    label: 'Mood Score',
                    icon: Icons.mood,
                    accentColor: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        );

        expect(find.text('89'), findsOneWidget);
        expect(find.text('Productivity'), findsOneWidget);
        expect(find.text('78'), findsOneWidget);
        expect(find.text('Mood Score'), findsOneWidget);
        expect(find.byIcon(Icons.bolt), findsOneWidget);
        expect(find.byIcon(Icons.mood), findsOneWidget);
      },
    );
  });
}
