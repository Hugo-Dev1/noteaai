// ============================================================
// [Presentation Layer] AI Providers
//
// Wires [AIOrchestrator] and all AI use cases into the Riverpod graph.
//
// Provider hierarchy:
//   notes_provider.dart
//     └── usageRepositoryProvider (keepAlive, @riverpod)
//   ai_provider.dart
//     gemmaDataSourceProvider (keepAlive)
//     geminiDataSourceProvider (keepAlive)
//     aiRepositoryProvider (keepAlive, depends on both datasources)
//       └── aiOrchestratorProvider (keepAlive, depends on aiRepo + usageRepo)
//             └── summarizeNotifierProvider  (autoDispose, action state)
//             └── extractTasksNotifierProvider (autoDispose, action state)
//             └── changeToneNotifierProvider  (autoDispose, action state)
//
// The action notifiers expose [AiActionState] — a sealed class the UI
// pattern-matches to render idle / loading / success / error states.
// ============================================================

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/local/gemma_datasource.dart';
import '../../data/datasources/remote/gemini_datasource.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../domain/entities/insights_data.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/usecases/ai_orchestrator.dart';
import '../../domain/usecases/change_tone_usecase.dart';
import '../../domain/usecases/extract_tasks_usecase.dart';
import '../../domain/usecases/generate_insights_usecase.dart';
import '../../domain/usecases/summarize_note_usecase.dart';
import 'notes_provider.dart';

part 'ai_provider.g.dart';

// ── Infrastructure Providers ─────────────────────────────────

/// Provides the singleton [GemmaDataSource] (on-device AI).
@Riverpod(keepAlive: true)
GemmaDataSource gemmaDataSource(Ref ref) => GemmaDataSourceImpl();

/// Provides the singleton [GeminiRemoteDataSource] (cloud AI).
@Riverpod(keepAlive: true)
GeminiRemoteDataSource geminiDataSource(Ref ref) =>
    GeminiRemoteDataSource.getInstance();

/// Provides [AiRepositoryImpl] wiring both datasources.
///
/// FutureProvider because [usageRepositoryProvider] is async (Isar-backed).
@Riverpod(keepAlive: true)
Future<AiRepositoryImpl> aiRepository(Ref ref) async {
  return AiRepositoryImpl(
    gemmaDataSource: ref.watch(gemmaDataSourceProvider),
    geminiDataSource: ref.watch(geminiDataSourceProvider),
  );
}

// ── Orchestrator Provider ─────────────────────────────────────

/// Provides the [AIOrchestrator] singleton.
///
/// The Orchestrator is the single entry point for all AI routing decisions.
/// Use cases read this provider via [ref.read(aiOrchestratorProvider.future)].
@Riverpod(keepAlive: true)
Future<AIOrchestrator> aiOrchestrator(Ref ref) async {
  final aiRepo = await ref.watch(aiRepositoryProvider.future);
  final usageRepo = await ref.watch(usageRepositoryProvider.future);
  return AIOrchestrator(
    aiRepository: aiRepo,
    usageRepository: usageRepo,
  );
}

// ── AI Action State ───────────────────────────────────────────

/// Represents the state of a single AI action (summarize, tone, extract).
///
/// Sealed class enables exhaustive pattern-matching in the UI without
/// null checks — every branch is handled at compile time.
sealed class AiActionState {
  const AiActionState();
}

/// Initial state — no AI action has been triggered yet.
final class AiActionIdle extends AiActionState {
  const AiActionIdle();
}

/// AI action in progress — show loading indicator.
final class AiActionLoading extends AiActionState {
  const AiActionLoading();
}

/// AI action completed successfully.
final class AiActionSuccess extends AiActionState {
  const AiActionSuccess(this.result);
  final String result;
}

/// AI action failed — [message] is developer-facing, not user-facing.
final class AiActionError extends AiActionState {
  const AiActionError(this.message);
  final String message;
}

// ── Summarize Notifier ────────────────────────────────────────

/// Manages the state of the "Summarize" AI action.
///
/// Observed by [EditorScreen] to display loading, result, and error states
/// in the AI overlay without blocking the note editor.
class SummarizeNotifier extends StateNotifier<AiActionState> {
  SummarizeNotifier(this._ref) : super(const AiActionIdle());

  final Ref _ref;

  /// Triggers summarization for [noteContent].
  ///
  /// Routes through [AIOrchestrator] — may use Gemma Nano or Gemini Flash
  /// depending on prompt length and budget status.
  Future<void> summarize(String noteContent) async {
    state = const AiActionLoading();
    try {
      final orchestrator = await _ref.read(aiOrchestratorProvider.future);
      final useCase = SummarizeNoteUseCase(orchestrator);
      final result = await useCase.execute(noteContent);
      state = AiActionSuccess(result.text);
    } catch (e) {
      state = AiActionError(e.toString());
    }
  }

  /// Resets to idle state (e.g. when the overlay is closed).
  void reset() => state = const AiActionIdle();
}

/// Provider for [SummarizeNotifier].
///
/// autoDispose: resets state when the editor screen is popped,
/// preventing stale summaries appearing on re-entry.
final summarizeNotifierProvider =
    StateNotifierProvider.autoDispose<SummarizeNotifier, AiActionState>(
  (ref) => SummarizeNotifier(ref),
);

// ── Extract Tasks Notifier ────────────────────────────────────

/// Manages the state of the "Extract Tasks" AI action.
class ExtractTasksNotifier extends StateNotifier<AiActionState> {
  ExtractTasksNotifier(this._ref) : super(const AiActionIdle());

  final Ref _ref;

  /// Extracts tasks from [noteContent] and emits a JSON list as the result.
  Future<void> extract(String noteContent) async {
    state = const AiActionLoading();
    try {
      final orchestrator = await _ref.read(aiOrchestratorProvider.future);
      final useCase = ExtractTasksUseCase(orchestrator);
      final tasks = await useCase.execute(noteContent);
      state = AiActionSuccess(tasks.join('\n'));
    } catch (e) {
      state = AiActionError(e.toString());
    }
  }

  void reset() => state = const AiActionIdle();
}

/// Provider for [ExtractTasksNotifier].
final extractTasksNotifierProvider =
    StateNotifierProvider.autoDispose<ExtractTasksNotifier, AiActionState>(
  (ref) => ExtractTasksNotifier(ref),
);

// ── Change Tone Notifier ──────────────────────────────────────

/// Manages the state of the "Change Tone" AI action.
class ChangeToneNotifier extends StateNotifier<AiActionState> {
  ChangeToneNotifier(this._ref) : super(const AiActionIdle());

  final Ref _ref;

  /// Rewrites [noteContent] in [targetTone] via the Orchestrator.
  Future<void> changeTone({
    required String noteContent,
    required String targetTone,
  }) async {
    state = const AiActionLoading();
    try {
      final orchestrator = await _ref.read(aiOrchestratorProvider.future);
      final useCase = ChangeToneUseCase(orchestrator);
      final result = await useCase.execute(
        content: noteContent,
        targetTone: targetTone,
      );
      state = AiActionSuccess(result.text);
    } catch (e) {
      state = AiActionError(e.toString());
    }
  }

  void reset() => state = const AiActionIdle();
}

/// Provider for [ChangeToneNotifier].
final changeToneNotifierProvider =
    StateNotifierProvider.autoDispose<ChangeToneNotifier, AiActionState>(
  (ref) => ChangeToneNotifier(ref),
);

// ── Expand Notifier ───────────────────────────────────────────

class ExpandNotifier extends StateNotifier<AiActionState> {
  ExpandNotifier(this._ref) : super(const AiActionIdle());
  final Ref _ref;

  Future<void> expand(String content) async {
    state = const AiActionLoading();
    try {
      final orchestrator = await _ref.read(aiOrchestratorProvider.future);
      final result = await orchestrator.route(prompt: content, task: AiTask.expand);
      state = AiActionSuccess(result.text);
    } catch (e) {
      state = AiActionError(e.toString());
    }
  }

  void reset() => state = const AiActionIdle();
}

final expandNotifierProvider =
    StateNotifierProvider.autoDispose<ExpandNotifier, AiActionState>(
  (ref) => ExpandNotifier(ref),
);

// ── Fix Grammar Notifier ──────────────────────────────────────

class FixGrammarNotifier extends StateNotifier<AiActionState> {
  FixGrammarNotifier(this._ref) : super(const AiActionIdle());
  final Ref _ref;

  Future<void> fixGrammar(String content) async {
    state = const AiActionLoading();
    try {
      final orchestrator = await _ref.read(aiOrchestratorProvider.future);
      final result = await orchestrator.route(prompt: content, task: AiTask.fixGrammar);
      state = AiActionSuccess(result.text);
    } catch (e) {
      state = AiActionError(e.toString());
    }
  }

  void reset() => state = const AiActionIdle();
}

final fixGrammarNotifierProvider =
    StateNotifierProvider.autoDispose<FixGrammarNotifier, AiActionState>(
  (ref) => FixGrammarNotifier(ref),
);

// ── Translate Notifier ────────────────────────────────────────

class TranslateNotifier extends StateNotifier<AiActionState> {
  TranslateNotifier(this._ref) : super(const AiActionIdle());
  final Ref _ref;

  Future<void> translate(String content, String targetLanguage) async {
    state = const AiActionLoading();
    try {
      final orchestrator = await _ref.read(aiOrchestratorProvider.future);
      final result = await orchestrator.route(
        prompt: content,
        task: AiTask.translate,
        params: {'targetLanguage': targetLanguage},
      );
      state = AiActionSuccess(result.text);
    } catch (e) {
      state = AiActionError(e.toString());
    }
  }

  void reset() => state = const AiActionIdle();
}

final translateNotifierProvider =
    StateNotifierProvider.autoDispose<TranslateNotifier, AiActionState>(
  (ref) => TranslateNotifier(ref),
);

// ── Format Text Notifier ──────────────────────────────────────

class FormatTextNotifier extends StateNotifier<AiActionState> {
  FormatTextNotifier(this._ref) : super(const AiActionIdle());
  final Ref _ref;

  Future<void> format(String content) async {
    state = const AiActionLoading();
    try {
      final orchestrator = await _ref.read(aiOrchestratorProvider.future);
      final result = await orchestrator.route(prompt: content, task: AiTask.formatText);
      state = AiActionSuccess(result.text);
    } catch (e) {
      state = AiActionError(e.toString());
    }
  }

  void reset() => state = const AiActionIdle();
}

final formatTextNotifierProvider =
    StateNotifierProvider.autoDispose<FormatTextNotifier, AiActionState>(
  (ref) => FormatTextNotifier(ref),
);

// ── Insights History Notifier ─────────────────────────────────

/// Manages the persisted history of AI insight analyses.
///
/// Each time the user generates insights, a new [InsightsSnapshot] is
/// prepended so the history is sorted newest-first. The list is persisted
/// to a JSON file in the app documents directory via path_provider.
class InsightsHistoryNotifier
    extends StateNotifier<AsyncValue<List<InsightsSnapshot>>> {
  InsightsHistoryNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final file = await _historyFile();
      if (!await file.exists()) {
        state = const AsyncValue.data([]);
        return;
      }
      final list = jsonDecode(await file.readAsString()) as List<dynamic>;
      final snapshots = list
          .map((e) => _snapshotFromJson(e as Map<String, dynamic>))
          .toList();
      state = AsyncValue.data(snapshots);
    } catch (_) {
      state = const AsyncValue.data([]);
    }
  }

  /// Prepends a new snapshot and persists the updated list.
  Future<void> addSnapshot(InsightsSnapshot snapshot) async {
    final current = state.valueOrNull ?? [];
    final updated = [snapshot, ...current];
    state = AsyncValue.data(updated);
    try {
      final file = await _historyFile();
      await file.writeAsString(
        jsonEncode(updated.map(_snapshotToJson).toList()),
      );
    } catch (_) {}
  }

  Future<File> _historyFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/insights_history.json');
  }

  // ── Serialization ─────────────────────────────────────────

  Map<String, dynamic> _snapshotToJson(InsightsSnapshot s) => {
        'generatedAt': s.generatedAt.toIso8601String(),
        'data': _dataToJson(s.data),
      };

  InsightsSnapshot _snapshotFromJson(Map<String, dynamic> j) =>
      InsightsSnapshot(
        generatedAt: DateTime.parse(j['generatedAt'] as String),
        data: _dataFromJson(j['data'] as Map<String, dynamic>),
      );

  Map<String, dynamic> _dataToJson(InsightsData d) => {
        'moodHistory': d.moodHistory
            .map((p) => {'dayOffset': p.dayOffset, 'score': p.score})
            .toList(),
        'topicDistribution': d.topicDistribution
            .map((t) => {'label': t.label, 'percentage': t.percentage, 'colorHex': t.colorHex})
            .toList(),
        'highlights': d.highlights
            .map((h) => {'type': h.type, 'title': h.title, 'description': h.description})
            .toList(),
        'newInsightsCount': d.newInsightsCount,
        'productivityScore': d.productivityScore,
        'overallMoodScore': d.overallMoodScore,
        'moodTrend': d.moodTrend,
        'weeklySummary': d.weeklySummary,
        'goals': d.goals
            .map((g) => {'goal': g.goal, 'status': g.status, 'evidence': g.evidence})
            .toList(),
        'recommendations': d.recommendations,
      };

  InsightsData _dataFromJson(Map<String, dynamic> j) => InsightsData(
        moodHistory: (j['moodHistory'] as List)
            .map((p) => MoodPoint(dayOffset: p['dayOffset'] as int, score: (p['score'] as num).toDouble()))
            .toList(),
        topicDistribution: (j['topicDistribution'] as List)
            .map((t) => TopicSlice(label: t['label'] as String, percentage: (t['percentage'] as num).toDouble(), colorHex: t['colorHex'] as String))
            .toList(),
        highlights: (j['highlights'] as List)
            .map((h) => AiHighlight(type: h['type'] as String, title: h['title'] as String, description: h['description'] as String))
            .toList(),
        newInsightsCount: j['newInsightsCount'] as int,
        productivityScore: (j['productivityScore'] as num).toDouble(),
        overallMoodScore: (j['overallMoodScore'] as num).toDouble(),
        moodTrend: (j['moodTrend'] as num).toDouble(),
        weeklySummary: j['weeklySummary'] as String? ?? InsightsData.mock().weeklySummary,
        goals: ((j['goals'] as List?) ?? [])
            .map((g) => GoalItem(goal: g['goal'] as String, status: g['status'] as String, evidence: g['evidence'] as String))
            .toList(),
        recommendations: ((j['recommendations'] as List?) ?? []).map((r) => r as String).toList(),
      );
}

/// Provider for [InsightsHistoryNotifier].
final insightsHistoryProvider = StateNotifierProvider<InsightsHistoryNotifier,
    AsyncValue<List<InsightsSnapshot>>>(
  (ref) => InsightsHistoryNotifier(),
);

// ── Insights Notifier ─────────────────────────────────────────

/// Manages the AI insights dashboard state.
///
/// On build: loads the most recent snapshot from history so the last
/// real analysis persists across hot reloads and app restarts.
/// On generateInsights: calls Gemini, saves to history, updates state.
@riverpod
class InsightsNotifier extends _$InsightsNotifier {
  @override
  Future<InsightsData> build() async {
    // Load the most recent saved analysis; fall back to mock if none exists.
    final history = ref.watch(insightsHistoryProvider).valueOrNull;
    if (history != null && history.isNotEmpty) {
      return history.first.data;
    }
    return InsightsData.mock();
  }

  /// Fetches real AI insights, saves to history, and updates state.
  Future<void> generateInsights() async {
    state = const AsyncValue.loading();
    try {
      final notes = await ref.read(notesNotifierProvider.future);
      final contents = notes.map((n) => '${n.title}\n${n.content}').toList();
      final orchestrator = await ref.read(aiOrchestratorProvider.future);
      final useCase = GenerateInsightsUseCase(orchestrator);
      final insights = await useCase.execute(contents);

      // Persist to history so Folders screen shows it.
      await ref.read(insightsHistoryProvider.notifier).addSnapshot(
            InsightsSnapshot(data: insights, generatedAt: DateTime.now()),
          );

      state = AsyncValue.data(insights);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
