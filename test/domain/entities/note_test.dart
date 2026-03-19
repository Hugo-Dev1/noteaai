// ============================================================
// [Test — RED phase] Note Entity Unit Tests
//
// Tests the pure domain entity Note. No infrastructure needed.
//
// Coverage:
//   1. copyWith() creates a copy with updated fields
//   2. copyWith() leaves unchanged fields untouched
//   3. Note with id=0 is a semantically new (unsaved) note
//   4. tags defaults to an empty list when not provided
//   5. Equality is based on id only (not content)
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/domain/entities/note.dart';

// ── Shared test helpers ───────────────────────────────────────

Note _buildNote({
  int id = 1,
  String title = 'Original Title',
  String content = 'Original content',
  String category = 'Work',
  String? summary,
  List<double>? embeddings,
  List<String> tags = const [],
}) {
  return Note(
    id: id,
    title: title,
    content: content,
    category: category,
    createdAt: DateTime(2026, 3, 1, 10, 0),
    updatedAt: DateTime(2026, 3, 1, 10, 0),
    summary: summary,
    embeddings: embeddings,
    tags: tags,
  );
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  group('Note entity', () {
    // ── copyWith ──────────────────────────────────────────────

    group('copyWith()', () {
      test(
        'returns a new Note with the updated title',
        () {
          final original = _buildNote();
          final updated = original.copyWith(title: 'New Title');

          expect(updated.title, equals('New Title'));
        },
      );

      test(
        'does not modify the original note when copying',
        () {
          final original = _buildNote(title: 'Keep This');
          original.copyWith(title: 'Changed');

          expect(original.title, equals('Keep This'),
              reason: 'Original must remain immutable after copyWith()');
        },
      );

      test(
        'preserves all unchanged fields when only title is updated',
        () {
          final original = _buildNote(
            content: 'Original content',
            category: 'Personal',
          );
          final updated = original.copyWith(title: 'New Title');

          expect(updated.content, equals('Original content'));
          expect(updated.category, equals('Personal'));
          expect(updated.id, equals(original.id));
          expect(updated.createdAt, equals(original.createdAt));
        },
      );

      test(
        'updates category field correctly',
        () {
          final original = _buildNote(category: 'Work');
          final updated = original.copyWith(category: 'Ideas');

          expect(updated.category, equals('Ideas'));
        },
      );

      test(
        'updates summary from null to a string value',
        () {
          final original = _buildNote(summary: null);
          final updated = original.copyWith(summary: 'AI-generated summary');

          expect(updated.summary, equals('AI-generated summary'));
        },
      );

      test(
        'updates updatedAt while keeping createdAt intact',
        () {
          final original = _buildNote();
          final newDate = DateTime(2026, 4, 15);
          final updated = original.copyWith(updatedAt: newDate);

          expect(updated.updatedAt, equals(newDate));
          expect(updated.createdAt, equals(original.createdAt),
              reason: 'createdAt must never change on update');
        },
      );

      test(
        'updates tags list correctly',
        () {
          final original = _buildNote(tags: ['old-tag']);
          final updated = original.copyWith(tags: ['new-tag', 'another-tag']);

          expect(updated.tags, equals(['new-tag', 'another-tag']));
        },
      );

      test(
        'updates embeddings from null to a vector',
        () {
          final original = _buildNote();
          final updated =
              original.copyWith(embeddings: [0.1, 0.2, 0.3]);

          expect(updated.embeddings, equals([0.1, 0.2, 0.3]));
        },
      );
    });

    // ── Default values ────────────────────────────────────────

    group('default values', () {
      test(
        'tags defaults to an empty list when not provided',
        () {
          final note = Note(
            id: 1,
            title: 'Title',
            content: 'Content',
            category: 'Work',
            createdAt: DateTime(2026, 1, 1),
            updatedAt: DateTime(2026, 1, 1),
          );

          expect(note.tags, isEmpty);
          expect(note.tags, isA<List<String>>());
        },
      );

      test(
        'summary is null by default',
        () {
          final note = Note(
            id: 1,
            title: 'Title',
            content: 'Content',
            category: 'Work',
            createdAt: DateTime(2026, 1, 1),
            updatedAt: DateTime(2026, 1, 1),
          );

          expect(note.summary, isNull);
        },
      );

      test(
        'embeddings is null by default',
        () {
          final note = Note(
            id: 1,
            title: 'Title',
            content: 'Content',
            category: 'Work',
            createdAt: DateTime(2026, 1, 1),
            updatedAt: DateTime(2026, 1, 1),
          );

          expect(note.embeddings, isNull);
        },
      );
    });

    // ── id = 0 semantics (new / unsaved note) ─────────────────

    group('new note with id = 0', () {
      test(
        'a freshly constructed note with id=0 has id equal to zero',
        () {
          final newNote = _buildNote(id: 0);
          expect(newNote.id, equals(0));
        },
      );

      test(
        'two notes with id=0 are considered equal (id-based equality)',
        () {
          final note1 = _buildNote(id: 0, title: 'Note A');
          final note2 = _buildNote(id: 0, title: 'Note B');

          // The domain equality rule: same id → same entity
          expect(note1, equals(note2),
              reason:
                  'Notes with id=0 are equal because equality is id-only');
        },
      );
    });

    // ── Equality & hashCode ───────────────────────────────────

    group('equality', () {
      test(
        'two notes with the same id are equal regardless of content',
        () {
          final note1 = _buildNote(id: 5, title: 'Title A');
          final note2 = _buildNote(id: 5, title: 'Title B');

          expect(note1, equals(note2));
        },
      );

      test(
        'two notes with different ids are not equal',
        () {
          final note1 = _buildNote(id: 1);
          final note2 = _buildNote(id: 2);

          expect(note1, isNot(equals(note2)));
        },
      );

      test(
        'hashCode is the same for two notes with the same id',
        () {
          final note1 = _buildNote(id: 42, title: 'A');
          final note2 = _buildNote(id: 42, title: 'B');

          expect(note1.hashCode, equals(note2.hashCode));
        },
      );

      test(
        'hashCode differs for notes with different ids',
        () {
          final note1 = _buildNote(id: 1);
          final note2 = _buildNote(id: 2);

          // This is not a strict requirement (hash collisions exist)
          // but with integer hashing it is deterministically true.
          expect(note1.hashCode, isNot(equals(note2.hashCode)));
        },
      );
    });
  });
}
