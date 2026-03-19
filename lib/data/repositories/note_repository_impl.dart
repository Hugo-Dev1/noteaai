// ============================================================
// [Data Layer] NoteRepositoryImpl
//
// Concrete implementation of [NoteRepository] (defined in Domain).
// Translates between domain entities and Isar models, and wraps
// all I/O exceptions in typed [Failure] objects.
//
// This is the Dependency Inversion Principle in action:
//   - Domain defines WHAT is needed (NoteRepository interface)
//   - Data defines HOW it is fulfilled (this class)
// The Domain layer never imports this file — only the DI container does.
//
// Error handling pattern: catch ALL exceptions here and convert them
// to [DatabaseFailure]. No raw exceptions should ever reach the domain
// or presentation layers.
// ============================================================

import '../../domain/entities/note.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/local/isar_datasource.dart';
import '../models/note_model.dart';

/// REPOSITORY IMPLEMENTATION: Note persistence via Isar.
///
/// Consumes [IsarDataSource] (injected via constructor) and converts
/// between [NoteModel] (Isar schema) and [Note] (domain entity).
class NoteRepositoryImpl implements NoteRepository {
  const NoteRepositoryImpl(this._localDataSource);

  final IsarDataSource _localDataSource;

  @override
  Future<({List<Note> notes, Failure? failure})> getAllNotes() async {
    try {
      final models = await _localDataSource.getAllNotes();
      return (
        notes: models.map((m) => m.toEntity()).toList(),
        failure: null,
      );
    } on Exception catch (e) {
      return (
        notes: <Note>[],
        failure: DatabaseFailure('Failed to load notes: $e'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> getNoteById(int id) async {
    try {
      final model = await _localDataSource.getNoteById(id);
      return (note: model?.toEntity(), failure: null);
    } on Exception catch (e) {
      return (
        note: null,
        failure: DatabaseFailure('Failed to get note $id: $e'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> saveNote(Note note) async {
    try {
      final model =
          await _localDataSource.saveNote(NoteModel.fromEntity(note));
      return (note: model.toEntity(), failure: null);
    } on Exception catch (e) {
      return (
        note: null,
        failure: DatabaseFailure('Failed to save note: $e'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> updateNote(Note note) async {
    try {
      // Isar's put() handles both insert and update via the same method.
      final model =
          await _localDataSource.saveNote(NoteModel.fromEntity(note));
      return (note: model.toEntity(), failure: null);
    } on Exception catch (e) {
      return (
        note: null,
        failure: DatabaseFailure('Failed to update note ${note.id}: $e'),
      );
    }
  }

  @override
  Future<Failure?> deleteNote(int id) async {
    try {
      await _localDataSource.deleteNote(id);
      return null;
    } on Exception catch (e) {
      return DatabaseFailure('Failed to delete note $id: $e');
    }
  }

  @override
  Future<({List<Note> notes, Failure? failure})> getNotesByCategory(
    String category,
  ) async {
    try {
      final models = await _localDataSource.getNotesByCategory(category);
      return (
        notes: models.map((m) => m.toEntity()).toList(),
        failure: null,
      );
    } on Exception catch (e) {
      return (
        notes: <Note>[],
        failure: DatabaseFailure(
          'Failed to load notes for category "$category": $e',
        ),
      );
    }
  }
}
