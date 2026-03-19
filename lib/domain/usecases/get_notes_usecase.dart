// ============================================================
// [Domain Layer] GetNotesUseCase
//
// Single-responsibility class: retrieve all notes from persistence.
//
// Why a dedicated UseCase class instead of calling the repository
// directly from a Riverpod provider?
// Use cases enforce the Single Responsibility Principle: each class
// represents exactly one operation the application can perform.
// This makes business logic self-documenting, independently testable,
// and easy to find when debugging — no hunting through provider files.
//
// Pattern: Interactor from Clean Architecture (Uncle Bob, 2012)
// ============================================================

import '../entities/note.dart';
import '../failures/failures.dart';
import '../repositories/note_repository.dart';

/// USE CASE: Retrieve all notes ordered by most recently updated.
///
/// Consumed by [NotesProvider] in the presentation layer.
/// The provider never imports [NoteRepository] directly — it only
/// sees this use case, keeping layer boundaries strict.
class GetNotesUseCase {
  const GetNotesUseCase(this._repository);

  final NoteRepository _repository;

  /// Executes the use case.
  ///
  /// Returns a record with [notes] on success or [failure] on error.
  /// The caller pattern:
  /// ```dart
  /// final result = await useCase.execute();
  /// if (result.failure != null) { /* handle error */ }
  /// ```
  Future<({List<Note> notes, Failure? failure})> execute() {
    return _repository.getAllNotes();
  }
}
