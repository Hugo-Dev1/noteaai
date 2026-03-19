// ============================================================
// [Data Layer] Gemma Local Data Source
//
// On-device AI using Gemma Nano via Android AICore (flutter_gemma).
//
// WHY ON-DEVICE?
//   - Zero cost (no API tokens consumed)
//   - Works offline
//   - User data never leaves the device
//   - Instant response for simple tasks
//
// FALLBACK STRATEGY:
// If Gemma Nano is unavailable (model not downloaded, iOS, older Android),
// an extractive rule-based algorithm provides useful results at zero cost.
// The fallback is explicitly labelled in debug output so developers know
// which path was taken during testing.
//
// To enable real Gemma Nano:
//   1. Add flutter_gemma to pubspec.yaml
//   2. Uncomment the _processWithGemma blocks below
//   3. Ensure the model binary is downloaded on the target device
// ============================================================

import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';

/// Abstract contract for on-device AI processing.
///
/// Allows [GemmaDataSourceImpl] to be swapped for a mock in unit tests
/// without requiring the actual Gemma model binary to be present.
abstract class GemmaDataSource {
  Future<String> process({required String prompt, required AiTask task});
  Future<bool> isAvailable();
}

/// On-device AI implementation with intelligent rule-based fallback.
///
/// Primary path:  flutter_gemma (Gemma Nano via Android AICore) [TODO]
/// Fallback path: Extractive summarization algorithm (works on all platforms)
class GemmaDataSourceImpl implements GemmaDataSource {
  // Tracks whether flutter_gemma was successfully initialised this session.
  // Remains false until the TODO integration block is uncommented.
  // Will be mutated to true when flutter_gemma init succeeds.
  // ignore: prefer_final_fields
  bool _gemmaInitialized = false;

  @override
  Future<bool> isAvailable() async {
    // TODO (Phase 4 enhancement): Check Android AICore availability via
    // flutter_gemma before reporting true. Example:
    //
    // try {
    //   final gemma = FlutterGemma.instance;
    //   await gemma.init(maxTokens: 512);
    //   _gemmaInitialized = true;
    //   return true;
    // } catch (_) {
    //   return false;
    // }
    //
    // Currently reports false so the Orchestrator falls back to cloud AI
    // for tasks that cannot use the rule-based extractor.
    return false;
  }

  @override
  Future<String> process({
    required String prompt,
    required AiTask task,
  }) async {
    if (kDebugMode) {
      debugPrint(
        '[GemmaDataSource] Processing task=$task locally '
        '(${_gemmaInitialized ? "gemma_nano" : "extractive_fallback"})',
      );
    }

    // TODO: uncomment when flutter_gemma is stable on target devices:
    // if (_gemmaInitialized) {
    //   return _processWithGemma(prompt, task);
    // }

    return _processWithFallback(prompt, task);
  }

  // ── Rule-based fallback ─────────────────────────────────────

  /// Dispatches to the appropriate rule-based processor.
  String _processWithFallback(String text, AiTask task) {
    return switch (task) {
      AiTask.summarize => _extractiveSummarize(text),
      AiTask.extractTasks => _extractTasksFallback(text),
      _ => _extractiveSummarize(text),
    };
  }

  /// Extractive summarization — selects the most informative sentences.
  ///
  /// Scoring heuristic:
  ///   - Position: first sentence scores 2×, last scores 1.5×, others 1×.
  ///   - Length: longer sentences (up to ~10 words) score higher.
  ///
  /// Takes the top-2 sentences and joins them. Falls back to a 150-char
  /// prefix if the text cannot be split into meaningful sentences.
  String _extractiveSummarize(String text) {
    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().length > 20)
        .toList();

    if (sentences.isEmpty) {
      return text.substring(0, text.length.clamp(0, 150));
    }

    final scored = sentences.asMap().entries.map((entry) {
      final index = entry.key;
      final sentence = entry.value;
      final positionScore = index == 0
          ? 2.0
          : index == sentences.length - 1
              ? 1.5
              : 1.0;
      final lengthScore = sentence.split(' ').length / 10.0;
      return (sentence: sentence, score: positionScore + lengthScore);
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    final topSentences = scored.take(2).map((s) => s.sentence).toList();
    return topSentences.join(' ');
  }

  /// Extracts lines that look like tasks or action items.
  ///
  /// Matches bullet points (-, •, *, ✓, □) and numbered lists.
  /// Falls back to scanning for imperative-style sentences when no
  /// bullet points are found.
  String _extractTasksFallback(String text) {
    final taskPattern = RegExp(
      r'(?:^|\n)\s*(?:[-•*✓□]|\d+\.)\s+(.+)',
      multiLine: true,
    );

    final tasks = taskPattern
        .allMatches(text)
        .map((m) => m.group(1)?.trim() ?? '')
        .where((t) => t.isNotEmpty)
        .take(10)
        .toList();

    if (tasks.isNotEmpty) {
      return '["${tasks.join('", "')}"]';
    }

    // Fallback: treat non-trivial sentence fragments as potential tasks.
    final imperatives = text
        .split(RegExp(r'[.!?\n]'))
        .where((s) => s.trim().length > 5)
        .take(5)
        .map((s) => s.trim())
        .toList();

    return '["${imperatives.join('", "')}"]';
  }
}
