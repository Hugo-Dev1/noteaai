// ============================================================
// [Domain Layer] Extract Tasks Use Case
//
// Parses a note's free-form content to extract actionable tasks.
// Delegates to [AIOrchestrator] for model routing, then parses
// the JSON array response into a typed Dart list.
// ============================================================

import 'ai_orchestrator.dart';
import '../../core/constants/app_constants.dart';

/// USE CASE: Extract actionable tasks from unstructured note content.
///
/// Example input:  "Talk to Sarah about the Q3 report. Book the room."
/// Example output: ["Talk to Sarah about the Q3 report", "Book the room"]
class ExtractTasksUseCase {
  const ExtractTasksUseCase(this._orchestrator);

  final AIOrchestrator _orchestrator;

  /// Extracts a list of actionable task strings from [noteContent].
  ///
  /// Returns an empty list if [noteContent] is blank.
  /// Parses the AI's JSON array response; falls back to a single-item
  /// list containing the raw response if parsing fails.
  Future<List<String>> execute(String noteContent) async {
    if (noteContent.trim().isEmpty) return [];

    final result = await _orchestrator.route(
      prompt: noteContent,
      task: AiTask.extractTasks,
    );

    return _parseTaskList(result.text);
  }

  /// Parses a JSON array string into a list of task strings.
  ///
  /// The AI is instructed to return ["task 1", "task 2", ...].
  /// If the response is malformed, the raw text is returned as a
  /// single-element list rather than surfacing a parse exception.
  List<String> _parseTaskList(String rawResponse) {
    try {
      final jsonStr = rawResponse.trim();
      // Lightweight JSON array parse — avoids importing dart:convert
      // for a simple string array.
      final items = jsonStr
          .replaceAll('[', '')
          .replaceAll(']', '')
          .split(',')
          .map((s) => s.trim().replaceAll('"', ''))
          .where((s) => s.isNotEmpty)
          .toList();
      return items.isEmpty ? [rawResponse] : items;
    } catch (_) {
      return [rawResponse];
    }
  }
}
