// ============================================================
// [Domain Layer] SaveNoteUseCase
//
// Handles creation of new notes. Applies business rules before
// delegating to the repository (e.g., setting timestamps,
// assigning default category).
//
// Business rules enforced here:
//   1. Title is trimmed and must not be empty after trimming.
//   2. [createdAt] and [updatedAt] are set to UTC now.
//   3. Default category is 'Personal' if not provided.
// ============================================================

import '../entities/note.dart';
import '../failures/failures.dart';
import '../repositories/note_repository.dart';

/// USE CASE: Persist a new note with validated and normalized data.
class SaveNoteUseCase {
  const SaveNoteUseCase(this._repository);

  final NoteRepository _repository;

  /// Creates a new [Note] from the provided fields and saves it.
  ///
  /// [id] is set to 0 — Isar will assign the real ID on insert.
  ///
  /// Returns the saved note (with assigned ID) on success,
  /// or a [Failure] if validation or persistence fails.
  Future<({Note? note, Failure? failure})> execute({
    required String title,
    required String content,
    String category = 'Personal',
    List<String> tags = const [],
  }) {
    final trimmedTitle = title.trim();

    // Business rule: a note without a title is not a valid note.
    // This guard lives here (domain) — NOT in the UI — because it
    // is a business constraint, not a presentation constraint.
    if (trimmedTitle.isEmpty) {
      return Future.value((
        note: null,
        failure: const UnexpectedFailure('Note title cannot be empty.'),
      ),);
    }

    final now = DateTime.now().toUtc();

    final note = Note(
      id: 0, // Isar auto-increments; 0 signals "new record"
      title: trimmedTitle,
      content: content.trim(),
      category: category,
      createdAt: now,
      updatedAt: now,
      tags: tags,
    );

    return _repository.saveNote(note);
  }
}
