// ============================================================
// [Domain Layer] NoteRepository — Abstract Interface
//
// Defines the CONTRACT for all note persistence operations.
// The Data layer provides the concrete implementation.
//
// Why an abstract interface in the Domain layer?
// This is the Dependency Inversion Principle (SOLID's 'D'):
// high-level policy (domain use cases) depends on abstractions,
// not on concrete implementations (Isar, SQLite, HTTP).
// Swapping the database requires zero changes to this file or
// any use case that depends on it.
// ============================================================

import '../entities/note.dart';
import '../failures/failures.dart';

/// Contract for all note persistence operations.
///
/// Implemented by [NoteRepositoryImpl] in the data layer.
/// Consumed by use cases in the domain layer.
/// Never import Isar or any DB package into this file.
abstract interface class NoteRepository {
  /// Returns all notes ordered by [updatedAt] descending.
  ///
  /// Returns [DatabaseFailure] if the local store is unavailable.
  Future<({List<Note> notes, Failure? failure})> getAllNotes();

  /// Returns a single note by [id], or null if not found.
  Future<({Note? note, Failure? failure})> getNoteById(int id);

  /// Persists a new note and returns it with the assigned [id].
  Future<({Note? note, Failure? failure})> saveNote(Note note);

  /// Updates an existing note. The [note.id] must already exist.
  Future<({Note? note, Failure? failure})> updateNote(Note note);

  /// Permanently deletes the note with the given [id].
  Future<Failure?> deleteNote(int id);

  /// Returns all notes matching the given [category].
  Future<({List<Note> notes, Failure? failure})> getNotesByCategory(
    String category,
  );
}
