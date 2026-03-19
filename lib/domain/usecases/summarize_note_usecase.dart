// ============================================================
// [Domain Layer] Summarize Note Use Case
//
// Delegates to [AIOrchestrator], which decides whether to use
// Gemma Nano (on-device, free) or Gemini Flash (cloud, tracked).
//
// Routing decision (made by the Orchestrator, not here):
//   prompt.length < 500 AND task=summarize → Gemma Nano
//   otherwise OR Gemma unavailable         → Gemini Flash
// ============================================================

import 'ai_orchestrator.dart';
import '../../core/constants/app_constants.dart';

/// USE CASE: Generate an AI summary of a note's content.
///
/// Returns [AiResult] which includes the text and metadata about
/// which model was used and the cost incurred (0.0 for on-device).
class SummarizeNoteUseCase {
  const SummarizeNoteUseCase(this._orchestrator);

  final AIOrchestrator _orchestrator;

  /// Generates a summary for the given [noteContent].
  ///
  /// Throws if [noteContent] is empty — validate before calling.
  Future<AiResult> execute(String noteContent) {
    return _orchestrator.route(
      prompt: noteContent,
      task: AiTask.summarize,
    );
  }
}
