// ============================================================
// [Domain Layer] Change Tone Use Case
//
// Rewrites note content in a specified tone using AI.
// Always routes to Gemini Pro/Flash — tone rewriting requires
// generative quality that the rule-based Gemma fallback cannot match.
//
// The Orchestrator will still route to on-device Gemma Nano only if
// Gemma Nano is truly available (flutter_gemma integrated) AND the
// prompt is short. In the current phase the extractive fallback is
// insufficient for tone changes, so cloud is always the effective path.
// ============================================================

import 'ai_orchestrator.dart';
import '../../core/constants/app_constants.dart';

/// USE CASE: Rewrite note content in a different tone.
///
/// Supported tones are defined in [supportedTones].
/// The UI should source its dropdown from this list to stay in sync.
class ChangeToneUseCase {
  const ChangeToneUseCase(this._orchestrator);

  final AIOrchestrator _orchestrator;

  /// Tones supported by the Gemini prompt template.
  ///
  /// Extending this list is the only change required to support new tones —
  /// both validation (here) and the prompt (in GeminiRemoteDataSource) use
  /// the same identifiers.
  static const List<String> supportedTones = [
    'professional',
    'casual',
    'formal',
    'friendly',
    'concise',
  ];

  /// Rewrites [content] in the specified [targetTone].
  ///
  /// Throws [ArgumentError] if [targetTone] is not in [supportedTones].
  /// Throws [ArgumentError] if [content] is empty.
  Future<AiResult> execute({
    required String content,
    required String targetTone,
  }) {
    if (!supportedTones.contains(targetTone)) {
      throw ArgumentError(
        'Tone "$targetTone" is not supported. Valid tones: $supportedTones',
      );
    }
    if (content.trim().isEmpty) {
      throw ArgumentError('Cannot rewrite an empty note.');
    }

    return _orchestrator.route(
      prompt: content,
      task: AiTask.changeTone,
      params: {'tone': targetTone},
    );
  }
}
