// ============================================================
// [Test — RED phase] Notes Provider Tests
//
// Tests Riverpod providers using ProviderContainer with overrides.
// This avoids any real Isar or network I/O — all dependencies
// are replaced with manual stubs.
//
// Coverage:
//   1. SelectedCategory defaults to 'All'
//   2. SelectedCategory.select() changes the state
//   3. NotesNotifier initial state is AsyncLoading
//   4. NotesNotifier emits AsyncData with notes on success
//   5. NotesNotifier emits AsyncError when repository returns a failure
//   6. budgetStatusProvider emits ok when budget is not exceeded
//   7. budgetStatusProvider emits warning when budget is exceeded
//      (Note: actual provider maps exceeded→warning, see notes_provider.dart)
//   8. currentMonthSpendProvider returns the correct spend amount
//
// Architecture note on overrides:
//   NotesNotifier.build() watches noteRepositoryProvider (a FutureProvider).
//   We override noteRepositoryProvider directly with a stub value, bypassing
//   the Isar stack entirely. This is the cleanest isolation strategy:
//   we never need to override isarDataSourceProvider.
// ============================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/domain/entities/ai_usage.dart';
import 'package:noteai/domain/entities/note.dart';
import 'package:noteai/domain/failures/failures.dart';
import 'package:noteai/domain/repositories/note_repository.dart';
import 'package:noteai/domain/repositories/usage_repository.dart';
import 'package:noteai/presentation/providers/notes_provider.dart';

// ── Manual stubs ──────────────────────────────────────────────

class _StubNoteRepository implements NoteRepository {
  final List<Note> notes;
  final Failure? getAllNotesFailure;

  _StubNoteRepository({
    this.notes = const [],
    this.getAllNotesFailure,
  });

  @override
  Future<({List<Note> notes, Failure? failure})> getAllNotes() async {
    if (getAllNotesFailure != null) {
      return (notes: <Note>[], failure: getAllNotesFailure);
    }
    return (notes: notes, failure: null);
  }

  @override
  Future<({Note? note, Failure? failure})> getNoteById(int id) async =>
      (note: null, failure: null);

  @override
  Future<({Note? note, Failure? failure})> saveNote(Note note) async =>
      (note: note, failure: null);

  @override
  Future<({Note? note, Failure? failure})> updateNote(Note note) async =>
      (note: note, failure: null);

  @override
  Future<Failure?> deleteNote(int id) async => null;

  @override
  Future<({List<Note> notes, Failure? failure})> getNotesByCategory(
    String category,
  ) async =>
      (notes: <Note>[], failure: null);
}

class _StubUsageRepository implements UsageRepository {
  final bool budgetExceeded;
  final double currentCostUsd;

  _StubUsageRepository({
    this.budgetExceeded = false,
    this.currentCostUsd = 0.0,
  });

  @override
  Future<bool> isBudgetExceeded() async => budgetExceeded;

  @override
  Future<BudgetStatus> canUseCloudAI() async {
    if (currentCostUsd >= 10.0) return BudgetStatus.blocked;
    if (currentCostUsd >= 8.0) return BudgetStatus.warning;
    return BudgetStatus.ok;
  }

  @override
  Future<Failure?> recordApiCall({
    required int inputTokens,
    required int outputTokens,
    required double costUsd,
  }) async =>
      null;

  @override
  Future<({AiUsage? usage, Failure? failure})> getCurrentMonthUsage() async {
    final usage = AiUsage(
      id: 1,
      month: DateTime.now().month,
      year: DateTime.now().year,
      totalInputTokens: 0,
      totalOutputTokens: 0,
      totalCostUsd: currentCostUsd,
      requestCount: 0,
    );
    return (usage: usage, failure: null);
  }

  @override
  Future<({List<AiUsage> history, Failure? failure})> getUsageHistory(
    int months,
  ) async =>
      (history: <AiUsage>[], failure: null);
}

// ── Helper factories ──────────────────────────────────────────

Note _buildNote({int id = 1, String title = 'Test Note'}) {
  return Note(
    id: id,
    title: title,
    content: 'Content',
    category: 'Work',
    createdAt: DateTime(2026, 3, 1),
    updatedAt: DateTime(2026, 3, 1),
  );
}

/// Creates a ProviderContainer with [noteRepository] overridden by [repo].
ProviderContainer _containerWithNoteRepo(NoteRepository repo) {
  return ProviderContainer(
    overrides: [
      noteRepositoryProvider.overrideWith((_) async => repo),
    ],
  );
}

/// Creates a ProviderContainer with [usageRepository] overridden by [repo].
ProviderContainer _containerWithUsageRepo(UsageRepository repo) {
  return ProviderContainer(
    overrides: [
      usageRepositoryProvider.overrideWith((_) async => repo),
    ],
  );
}

// ── Tests ─────────────────────────────────────────────────────

void main() {
  // ── SelectedCategory provider ─────────────────────────────

  group('SelectedCategory provider', () {
    test(
      'defaults to "All"',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(container.read(selectedCategoryProvider), equals('All'));
      },
    );

    test(
      'select() changes the state to the given category',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(selectedCategoryProvider.notifier).select('Work');

        expect(container.read(selectedCategoryProvider), equals('Work'));
      },
    );

    test(
      'select() can change to each valid category',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        for (final category in ['All', 'Work', 'Ideas', 'Personal']) {
          container.read(selectedCategoryProvider.notifier).select(category);
          expect(container.read(selectedCategoryProvider), equals(category));
        }
      },
    );

    test(
      'select() updates state from non-default to another value',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(selectedCategoryProvider.notifier).select('Work');
        container.read(selectedCategoryProvider.notifier).select('Personal');

        expect(container.read(selectedCategoryProvider), equals('Personal'));
      },
    );
  });

  // ── NotesNotifier provider ────────────────────────────────

  group('NotesNotifier provider', () {
    test(
      'initial state is AsyncLoading before build() resolves',
      () {
        final container = _containerWithNoteRepo(_StubNoteRepository());
        addTearDown(container.dispose);

        // Read immediately before any async resolution
        expect(
          container.read(notesNotifierProvider),
          isA<AsyncLoading<List<Note>>>(),
        );
      },
    );

    test(
      'emits AsyncData with empty list when repository has no notes',
      () async {
        final repo = _StubNoteRepository(notes: []);
        final container = _containerWithNoteRepo(repo);
        addTearDown(container.dispose);

        // Wait for the provider to resolve
        final result = await container.read(notesNotifierProvider.future);

        expect(result, isEmpty);
      },
    );

    test(
      'emits AsyncData with notes list on successful fetch',
      () async {
        final notes = [
          _buildNote(id: 1, title: 'Note One'),
          _buildNote(id: 2, title: 'Note Two'),
          _buildNote(id: 3, title: 'Note Three'),
        ];
        final repo = _StubNoteRepository(notes: notes);
        final container = _containerWithNoteRepo(repo);
        addTearDown(container.dispose);

        final result = await container.read(notesNotifierProvider.future);

        expect(result, hasLength(3));
        expect(result.map((n) => n.title),
            containsAll(['Note One', 'Note Two', 'Note Three']));
      },
    );

    test(
      'emits AsyncError when repository returns a failure',
      () async {
        const failure = DatabaseFailure('Isar connection failed');
        final repo = _StubNoteRepository(getAllNotesFailure: failure);
        final container = _containerWithNoteRepo(repo);
        addTearDown(container.dispose);

        // Wait for the provider to settle into an error state
        await expectLater(
          container.read(notesNotifierProvider.future),
          throwsA(isA<DatabaseFailure>()),
        );

        final state = container.read(notesNotifierProvider);
        expect(state, isA<AsyncError<List<Note>>>());
      },
    );

    test(
      'state becomes AsyncData<List<Note>> after build() resolves',
      () async {
        final notes = [_buildNote(id: 1)];
        final repo = _StubNoteRepository(notes: notes);
        final container = _containerWithNoteRepo(repo);
        addTearDown(container.dispose);

        await container.read(notesNotifierProvider.future);

        expect(
          container.read(notesNotifierProvider),
          isA<AsyncData<List<Note>>>(),
        );
      },
    );
  });

  // ── budgetStatus provider ─────────────────────────────────

  group('budgetStatus provider', () {
    test(
      'emits BudgetStatus.ok when spend is below warning threshold',
      () async {
        final repo = _StubUsageRepository(currentCostUsd: 3.0);
        final container = _containerWithUsageRepo(repo);
        addTearDown(container.dispose);

        final status = await container.read(budgetStatusProvider.future);

        expect(status, equals(BudgetStatus.ok));
      },
    );

    test(
      r'emits BudgetStatus.warning when spend is between $8 and $10',
      () async {
        final repo = _StubUsageRepository(currentCostUsd: 8.5);
        final container = _containerWithUsageRepo(repo);
        addTearDown(container.dispose);

        final status = await container.read(budgetStatusProvider.future);

        expect(status, equals(BudgetStatus.warning));
      },
    );

    test(
      r'emits BudgetStatus.blocked when spend reaches $10',
      () async {
        final repo = _StubUsageRepository(currentCostUsd: 10.0);
        final container = _containerWithUsageRepo(repo);
        addTearDown(container.dispose);

        final status = await container.read(budgetStatusProvider.future);

        // Bug fix: before this fix, blocked was never returned by the provider.
        // Now canUseCloudAI() is used instead of isBudgetExceeded().
        expect(status, equals(BudgetStatus.blocked));
      },
    );
  });

  // ── currentMonthSpend provider ────────────────────────────

  group('currentMonthSpend provider', () {
    test(
      'returns 0.0 when there is no recorded spend',
      () async {
        final repo = _StubUsageRepository(currentCostUsd: 0.0);
        final container = _containerWithUsageRepo(repo);
        addTearDown(container.dispose);

        final spend = await container.read(currentMonthSpendProvider.future);

        expect(spend, equals(0.0));
      },
    );

    test(
      'returns the correct spend when usage exists',
      () async {
        final repo = _StubUsageRepository(currentCostUsd: 3.75);
        final container = _containerWithUsageRepo(repo);
        addTearDown(container.dispose);

        final spend = await container.read(currentMonthSpendProvider.future);

        expect(spend, closeTo(3.75, 0.001));
      },
    );

    test(
      'returns the full budget amount when fully spent',
      () async {
        final repo = _StubUsageRepository(currentCostUsd: 10.0);
        final container = _containerWithUsageRepo(repo);
        addTearDown(container.dispose);

        final spend = await container.read(currentMonthSpendProvider.future);

        expect(spend, closeTo(10.0, 0.001));
      },
    );
  });
}
