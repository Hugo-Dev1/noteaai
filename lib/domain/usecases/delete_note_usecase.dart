// ============================================================
// [Domain Layer] DeleteNoteUseCase
//
// Handles permanent deletion of a note by its ID.
// Future extension: could enforce a soft-delete or trash policy here
// without modifying any repository or presentation code.
// ============================================================

import '../failures/failures.dart';
import '../repositories/note_repository.dart';

/// USE CASE: Permanently delete a note by its [id].
class DeleteNoteUseCase {
  const DeleteNoteUseCase(this._repository);

  final NoteRepository _repository;

  /// Executes the deletion.
  ///
  /// Returns null on success, or a [Failure] if the operation fails.
  Future<Failure?> execute(int id) {
    return _repository.deleteNote(id);
  }
}
