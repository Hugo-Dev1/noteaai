// ============================================================
// [Presentation Layer] Notes Providers — @riverpod con Code Generation
//
// FASE 2: Migrados de declaración manual a @riverpod annotations.
// El code generator (riverpod_generator) produce notes_provider.g.dart
// que contiene los tipos *Provider y *Ref necesarios.
//
// Por qué @riverpod sobre declaración manual?
//   - Type safety: el generador produce tipos Ref específicos por provider
//     (NotesNotifierRef, SelectedCategoryRef), evitando usos incorrectos de Ref.
//   - Consistencia: un único patrón de declaración en todo el proyecto.
//   - Auto-dispose por defecto: evita memory leaks sin configuración manual.
//
// Después de modificar este archivo, ejecutar:
//   dart run build_runner build --delete-conflicting-outputs
//
// Jerarquía de providers:
//   isarDataSourceProvider (singleton)
//     └── noteRepositoryProvider (singleton)
//           └── NotesNotifier (stateful CRUD)
//   usageRepositoryProvider (singleton)
//     └── budgetStatusProvider
// ============================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/local/isar_datasource.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../data/repositories/usage_repository_impl.dart';
import '../../domain/entities/note.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/repositories/usage_repository.dart';
import '../../domain/usecases/delete_note_usecase.dart';
import '../../domain/usecases/get_notes_usecase.dart';
import '../../domain/usecases/save_note_usecase.dart';

// Archivo generado por riverpod_generator. No editar manualmente.
part 'notes_provider.g.dart';

// ── Infrastructure Providers ────────────────────────────────

/// Provee la instancia singleton de [IsarDataSource].
///
/// keepAlive: true porque la conexión a Isar debe vivir durante todo
/// el ciclo de vida de la app. Auto-dispose cerraría la DB al salir
/// de una pantalla, forzando re-inicializaciones costosas.
///
/// Por qué FutureProvider y no Provider?
/// IsarDataSourceImpl.getInstance() es asíncrono (requiere I/O de disco).
/// FutureProvider maneja el estado async (loading/data/error) automáticamente.
@Riverpod(keepAlive: true)
Future<IsarDataSource> isarDataSource(Ref ref) async {
  // getInstance() garantiza que la DB se abre exactamente una vez
  // por ciclo de vida (patrón singleton). Si main() ya la inicializó,
  // esta llamada retorna la instancia cacheada instantáneamente.
  return IsarDataSourceImpl.getInstance();
}

/// Provee la implementación de [NoteRepository] como singleton.
///
/// Depende de [isarDataSourceProvider] — Riverpod resuelve la dependencia
/// automáticamente y re-evalúa este provider si el datasource cambia.
@Riverpod(keepAlive: true)
Future<NoteRepository> noteRepository(Ref ref) async {
  final dataSource = await ref.watch(isarDataSourceProvider.future);
  return NoteRepositoryImpl(dataSource);
}

/// Provee la implementación de [UsageRepository] (Budget Guardian) como singleton.
@Riverpod(keepAlive: true)
Future<UsageRepository> usageRepository(Ref ref) async {
  final dataSource = await ref.watch(isarDataSourceProvider.future);
  return UsageRepositoryImpl(dataSource);
}

// ── State Classes ─────────────────────────────────────────

/// Estado de la lista de notas en la pantalla principal.
///
/// Se mantiene como sealed class porque los providers @riverpod de tipo
/// AsyncNotifier exponen el estado como AsyncValue<List<Note>>, que ya
/// tiene los estados loading/data/error. Sin embargo, conservamos estas
/// clases para los componentes que necesiten un estado más granular
/// (por ejemplo, distinguir "error al borrar" de "error al cargar").
sealed class NoteListState {
  const NoteListState();
}

/// Estado inicial de carga — visible en el primer arranque de la app.
final class NoteListLoading extends NoteListState {
  const NoteListLoading();
}

/// Notas cargadas exitosamente.
final class NoteListLoaded extends NoteListState {
  const NoteListLoaded(this.notes);
  final List<Note> notes;
}

/// Estado de error — falla persistida desde el repositorio.
final class NoteListError extends NoteListState {
  const NoteListError(this.failure);
  final Failure failure;
}

// ── Notes Notifier ─────────────────────────────────────────

/// Notifier que gestiona la lista completa de notas con operaciones CRUD.
///
/// Extiende AsyncNotifier en lugar de StateNotifier por dos razones:
///   1. El estado inicial (build()) es asíncrono — AsyncNotifier lo maneja
///      nativamente sin boilerplate de inicialización.
///   2. Riverpod convierte automáticamente las excepciones en AsyncError,
///      evitando la necesidad de try/catch en cada método.
///
/// ref.invalidateSelf() es el mecanismo de refresco preferido porque
/// re-ejecuta build() y actualiza todos los widgets observadores en
/// el siguiente frame, garantizando consistencia.
@riverpod
class NotesNotifier extends _$NotesNotifier {
  @override
  Future<List<Note>> build() async {
    // Obtener el repositorio (resuelto por el provider keepAlive).
    final repo = await ref.watch(noteRepositoryProvider.future);
    final useCase = GetNotesUseCase(repo);
    final result = await useCase.execute();

    // Convertir el Failure del dominio en una excepción para que
    // AsyncNotifier lo capture como AsyncError y la UI pueda pattern-match.
    if (result.failure != null) {
      throw result.failure!;
    }
    return result.notes;
  }

  /// Guarda una nota nueva y refresca la lista.
  ///
  /// ref.invalidateSelf() marca este notifier como inválido, lo que
  /// provoca que build() se re-ejecute y los widgets observadores reciban
  /// el nuevo estado con la nota añadida.
  Future<void> addNote({
    required String title,
    required String content,
    String category = 'Personal',
    List<String> tags = const [],
  }) async {
    // ref.read (no watch) porque no queremos reaccionar al cambio del repo
    // durante la operación — solo necesitamos el valor actual.
    final repo = await ref.read(noteRepositoryProvider.future);
    final useCase = SaveNoteUseCase(repo);
    final result = await useCase.execute(
      title: title,
      content: content,
      category: category,
      tags: tags,
    );

    if (result.failure != null) {
      throw result.failure!;
    }

    // Invalidar para forzar re-fetch desde Isar con la nota recién guardada.
    ref.invalidateSelf();
  }

  /// Actualiza una nota existente por [id] con los nuevos campos.
  Future<void> updateNote({
    required int id,
    required String title,
    required String content,
    String category = 'Personal',
  }) async {
    final repo = await ref.read(noteRepositoryProvider.future);
    final now = DateTime.now().toUtc();

    // Fetch the existing note to preserve createdAt and other fields.
    final existing = await repo.getNoteById(id);
    final base = existing.note;

    final updated = Note(
      id: id,
      title: title.trim(),
      content: content.trim(),
      category: category,
      createdAt: base?.createdAt ?? now,
      updatedAt: now,
      summary: base?.summary,
      tags: base?.tags ?? const [],
    );

    final result = await repo.updateNote(updated);
    if (result.failure != null) throw result.failure!;
    ref.invalidateSelf();
  }

  /// Puebla la base de datos con notas de prueba ricas en contenido.
  /// Solo se ejecuta si la DB está vacía — no duplica datos.
  Future<void> seedTestNotes() async {
    final current = await future;
    if (current.isNotEmpty) return;

    const testNotes = [
      (
        title: 'Q2 Product Roadmap',
        category: 'Work',
        content: '''Key initiatives for Q2 2026:

- Launch the AI-powered search feature by April 15
- Migrate legacy authentication to OAuth 2.0
- Reduce API response times by 40% through caching layer
- Onboard 3 new enterprise clients (Acme Corp, TechFlow, NovaSoft)
- Complete accessibility audit and WCAG 2.1 compliance

Team blockers to resolve:
- Backend team needs database schema approval by March 20
- Design handoff for mobile app v2.0 delayed — follow up with Maria
- Budget approval pending for AWS infrastructure upgrade

Success metrics: 95% uptime SLA, NPS score > 50, <2s page load''',
        tags: ['roadmap', 'planning', 'q2'],
      ),
      (
        title: 'Weekly Reflection — March 14',
        category: 'Personal',
        content: '''What went well this week:
I finally finished the refactor of the payment module. It took longer than expected but the code is much cleaner now. The team seemed happy with the PR review.

Had a great 1:1 with my manager — she mentioned I'm being considered for the senior engineer promotion. Need to document my impact more consistently.

What could improve:
I've been sleeping late and skipping morning workouts. Energy levels have been lower than usual. Starting Monday I'm committing to 7am wake-ups.

Feeling a bit burnt out from the constant context-switching between 3 projects. Need to block deep work time in my calendar.

Grateful for: the supportive team, finally making progress on side project, good coffee''',
        tags: ['reflection', 'personal-growth'],
      ),
      (
        title: 'App Architecture Ideas — AI Notes',
        category: 'Ideas',
        content: '''Brainstorming for the NoteAI architecture:

Core concept: Selective Intelligence — route AI tasks to the cheapest model that can handle them adequately.

Decision tree:
1. Is the prompt < 500 chars AND task is summarization? → Gemma Nano (free)
2. Is the budget > \$8 spent? → warn user, still allow
3. Is budget >= \$10? → force local only
4. Otherwise → Gemini Flash for speed, Pro for quality

Interesting patterns to explore:
- Semantic search using text embeddings stored in Isar
- Automatic tagging using zero-shot classification
- Mood tracking by analyzing sentiment across notes over time
- Burnout detection by identifying stress language patterns

Technical challenges:
- flutter_gemma is still in early release, Android AICore availability varies
- Embedding vectors are large (768 dimensions) — need to think about storage
- Cosine similarity search at scale requires indexing strategy''',
        tags: ['architecture', 'ai', 'flutter'],
      ),
      (
        title: 'Meeting Notes — Sprint Planning',
        category: 'Work',
        content: '''Sprint 23 Planning — March 14, 2026
Attendees: Alex, Maria, James, Sarah, Hugo

Story points committed: 42 points

Selected tickets:
- AUTH-234: Implement refresh token rotation (8 pts) — Alex
- UI-089: Redesign onboarding flow (13 pts) — Maria
- API-156: Rate limiting middleware (5 pts) — James
- INFRA-078: Set up staging environment (8 pts) — Sarah
- BUG-445: Fix race condition in checkout (8 pts) — Hugo

Definition of Done reminder:
✓ Unit tests written
✓ PR reviewed by 2 engineers
✓ QA sign-off
✓ Documentation updated

Next retrospective: March 28
Action item: Hugo to set up automated performance benchmarks before April 1''',
        tags: ['meeting', 'sprint', 'agile'],
      ),
      (
        title: 'Books to Read — 2026',
        category: 'Personal',
        content: '''Reading list for this year:

Currently reading:
- "A Philosophy of Software Design" by John Ousterhout — 60% done, excellent
- "Atomic Habits" by James Clear — started last week

Up next:
- "Designing Data-Intensive Applications" by Martin Kleppmann
- "The Pragmatic Programmer" (re-read, it's been 3 years)
- "Staff Engineer" by Will Larson — relevant for career growth

Recently finished:
- "Clean Architecture" by Robert Martin — ⭐⭐⭐⭐⭐
- "System Design Interview" Vol 2 — useful for interviews
- "Deep Work" by Cal Newport — changed how I schedule focus time

Goal: 1 technical book per month, 1 non-technical every 2 months''',
        tags: ['books', 'learning', 'reading-list'],
      ),
      (
        title: 'Startup Idea — AI Expense Tracker',
        category: 'Ideas',
        content: '''Problem: people don't know where their money goes until it's too late.

Solution concept: An expense tracker that uses AI to automatically categorize transactions, detect unusual spending patterns, and predict end-of-month balance.

Key differentiators:
1. Connect to bank via open banking API (no manual entry)
2. Natural language queries: "How much did I spend on food last month?"
3. Proactive alerts: "You're on track to overspend in dining by \$200 this month"
4. Smart savings suggestions based on spending patterns

Tech stack idea:
- Flutter (cross-platform mobile)
- Plaid API for bank connections
- Gemini Pro for natural language processing
- On-device categorization for privacy

Revenue model: Freemium — basic free, \$5/month for AI insights and predictions

Next steps: validate with 10 potential users before building anything''',
        tags: ['startup', 'fintech', 'idea-validation'],
      ),
    ];

    for (final note in testNotes) {
      await addNote(
        title: note.title,
        category: note.category,
        content: note.content,
        tags: note.tags,
      );
    }
  }

  /// Elimina una nota por [id] y refresca la lista.
  Future<void> removeNote(int id) async {
    final repo = await ref.read(noteRepositoryProvider.future);
    final useCase = DeleteNoteUseCase(repo);
    final failure = await useCase.execute(id);

    if (failure != null) {
      throw failure;
    }

    ref.invalidateSelf();
  }
}

// ── Category Filter Provider ────────────────────────────────

/// Categoría seleccionada actualmente para filtrar notas en la home screen.
///
/// @riverpod sin keepAlive usa auto-dispose — este provider se destruye
/// cuando no hay widgets observándolo, lo que es el comportamiento
/// correcto para estado de UI efímero como un filtro de pantalla.
@riverpod
class SelectedCategory extends _$SelectedCategory {
  @override
  String build() => 'All';

  /// Cambia la categoría seleccionada y actualiza todos los observadores.
  void select(String category) => state = category;
}

// ── Budget Guardian Providers ───────────────────────────────

/// Verifica si el uso de IA en la nube está permitido dado el gasto del mes.
///
/// Retorna los 3 estados correctos del Budget Guardian:
///   - [BudgetStatus.ok]      → spend < $8
///   - [BudgetStatus.warning] → $8 <= spend < $10
///   - [BudgetStatus.blocked] → spend >= $10 (fuerza modo local)
///
/// Bug fix: antes usaba isBudgetExceeded() (bool) que colapsaba
/// warning y blocked en un solo estado. Ahora usa canUseCloudAI()
/// que retorna el enum completo con los 3 estados diferenciados.
@riverpod
Future<BudgetStatus> budgetStatus(Ref ref) async {
  final repo = await ref.watch(usageRepositoryProvider.future);
  return repo.canUseCloudAI();
}

/// Gasto total en USD del mes actual para mostrar en la UI de insights.
@riverpod
Future<double> currentMonthSpend(Ref ref) async {
  final repo = await ref.watch(usageRepositoryProvider.future);
  final result = await repo.getCurrentMonthUsage();
  return result.usage?.totalCostUsd ?? 0.0;
}
