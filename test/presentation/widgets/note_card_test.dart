// ============================================================
// [Test — RED phase] NoteCard Widget Tests
//
// Tests the NoteCard and NoteCardSkeleton widgets in isolation.
// No Riverpod providers needed — NoteCard is stateless and
// receives a Note entity plus callbacks via constructor params.
//
// Coverage:
//   1. Displays the note title
//   2. Displays category badge in uppercase
//   3. Shows summary text when note.summary is not null
//   4. Shows content preview when summary is null
//   5. onTap callback fires when card is tapped
//   6. onLongPress callback fires on long press
//   7. NoteCardSkeleton renders without errors
//   8. NoteCard renders with a null onTap (optional parameter)
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/domain/entities/note.dart';
import 'package:noteai/presentation/widgets/note_card.dart';

// ── Test helpers ──────────────────────────────────────────────

/// Wraps a widget in a minimal MaterialApp + Scaffold for widget testing.
///
/// We do NOT use a custom theme here to keep tests independent of the
/// app theme implementation. Material 3 defaults are sufficient.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1325EC),
      ),
    ),
    home: Scaffold(body: child),
  );
}

/// A complete Note entity for use across multiple tests.
Note _buildNote({
  int id = 1,
  String title = 'Test Note Title',
  String content = 'This is the note content for testing purposes.',
  String category = 'Work',
  String? summary,
}) {
  return Note(
    id: id,
    title: title,
    content: content,
    category: category,
    createdAt: DateTime(2026, 3, 1),
    updatedAt: DateTime(2026, 3, 1),
    summary: summary,
  );
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('NoteCard', () {
    // ── Title rendering ───────────────────────────────────────

    testWidgets(
      'displays the note title',
      (tester) async {
        final note = _buildNote(title: 'My Important Note');

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        expect(find.text('My Important Note'), findsOneWidget);
      },
    );

    // ── Category badge ────────────────────────────────────────

    testWidgets(
      'displays the category badge with label in uppercase',
      (tester) async {
        final note = _buildNote(category: 'Work');

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        // _CategoryBadge calls label.toUpperCase()
        expect(find.text('WORK'), findsOneWidget);
      },
    );

    testWidgets(
      'displays the personal category badge in uppercase',
      (tester) async {
        final note = _buildNote(category: 'Personal');

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        expect(find.text('PERSONAL'), findsOneWidget);
      },
    );

    testWidgets(
      'displays the ideas category badge in uppercase',
      (tester) async {
        final note = _buildNote(category: 'Ideas');

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        expect(find.text('IDEAS'), findsOneWidget);
      },
    );

    // ── Summary vs content preview ────────────────────────────

    testWidgets(
      'shows AI summary text when note.summary is not null',
      (tester) async {
        final note = _buildNote(
          content: 'Raw content that should not appear',
          summary: 'AI-generated summary text',
        );

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        expect(find.text('AI-generated summary text'), findsOneWidget);
      },
    );

    testWidgets(
      'does not show raw content when note.summary is present',
      (tester) async {
        final note = _buildNote(
          content: 'Raw content that should NOT appear',
          summary: 'AI summary is here instead',
        );

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        expect(
          find.text('Raw content that should NOT appear'),
          findsNothing,
          reason: 'When summary is present, content preview must be hidden',
        );
      },
    );

    testWidgets(
      'shows content preview when note.summary is null',
      (tester) async {
        final note = _buildNote(
          content: 'Content preview shown here',
          summary: null,
        );

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        expect(find.text('Content preview shown here'), findsOneWidget);
      },
    );

    // ── Tap callbacks ─────────────────────────────────────────

    testWidgets(
      'calls onTap callback when card is tapped',
      (tester) async {
        bool tapped = false;
        final note = _buildNote();

        await tester.pumpWidget(
          _wrap(NoteCard(note: note, onTap: () => tapped = true)),
        );

        await tester.tap(find.byType(NoteCard));
        await tester.pump();

        expect(tapped, isTrue);
      },
    );

    testWidgets(
      'calls onLongPress callback when card is long-pressed',
      (tester) async {
        bool longPressed = false;
        final note = _buildNote();

        await tester.pumpWidget(
          _wrap(
            NoteCard(
              note: note,
              onLongPress: () => longPressed = true,
            ),
          ),
        );

        await tester.longPress(find.byType(NoteCard));
        await tester.pump();

        expect(longPressed, isTrue);
      },
    );

    testWidgets(
      'renders without errors when onTap is null',
      (tester) async {
        final note = _buildNote();

        // Should not throw when tapped with null callback
        await tester.pumpWidget(
          _wrap(NoteCard(note: note)),
        );

        await tester.tap(find.byType(NoteCard));
        await tester.pump();

        // No exception = pass
        expect(find.byType(NoteCard), findsOneWidget);
      },
    );

    // ── Timestamp ─────────────────────────────────────────────

    testWidgets(
      'displays a relative timestamp row',
      (tester) async {
        final note = _buildNote();

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        // The schedule icon is always present in _RelativeTimestamp
        expect(find.byIcon(Icons.schedule), findsOneWidget);
      },
    );

    // ── More-vert icon ────────────────────────────────────────

    testWidgets(
      'displays the overflow menu icon (more_vert)',
      (tester) async {
        final note = _buildNote();

        await tester.pumpWidget(_wrap(NoteCard(note: note)));

        expect(find.byIcon(Icons.more_vert), findsOneWidget);
      },
    );

    // ── Multiple notes in same widget tree ────────────────────

    testWidgets(
      'can render multiple NoteCards in the same widget tree',
      (tester) async {
        final note1 = _buildNote(id: 1, title: 'First Note');
        final note2 = _buildNote(id: 2, title: 'Second Note');

        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                NoteCard(note: note1),
                NoteCard(note: note2),
              ],
            ),
          ),
        );

        expect(find.text('First Note'), findsOneWidget);
        expect(find.text('Second Note'), findsOneWidget);
      },
    );
  });

  // ── NoteCardSkeleton ─────────────────────────────────────────
  //
  // NoteCardSkeleton uses flutter_animate with c.repeat() — an infinite
  // animation that leaves a pending timer after dispose. We use
  // `tester.pump()` (NOT pumpAndSettle) to render one frame and verify
  // the widget tree, then immediately check before the timer fires again.

  group('NoteCardSkeleton', () {
    testWidgets(
      'renders without errors',
      (tester) async {
        await tester.pumpWidget(_wrap(const NoteCardSkeleton()));
        // Pump one animation frame to progress past initial state
        await tester.pump(const Duration(milliseconds: 1));

        expect(find.byType(NoteCardSkeleton), findsOneWidget);
      },
    );

    testWidgets(
      'renders a Container child',
      (tester) async {
        await tester.pumpWidget(_wrap(const NoteCardSkeleton()));
        await tester.pump(const Duration(milliseconds: 1));

        // NoteCardSkeleton wraps an animated Container
        expect(find.byType(Container), findsWidgets);
      },
    );

    testWidgets(
      'multiple skeletons render without errors',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                NoteCardSkeleton(),
                NoteCardSkeleton(),
                NoteCardSkeleton(),
              ],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 1));

        expect(find.byType(NoteCardSkeleton), findsNWidgets(3));
      },
    );
  });
}
