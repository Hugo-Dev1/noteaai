# Architectural Decisions — NoteAI

This document explains the *why* behind the most significant technical decisions in NoteAI.
It is written for engineers and technical recruiters who want to understand reasoning, not just implementation.

Each entry follows the Architecture Decision Record (ADR) format: context, decision, rationale, and trade-offs accepted.

---

## ADR-001: Clean Architecture over Feature-First folder structure

**Status:** Accepted
**Decision date:** Phase 1

### Decision

The project uses a strict 3-layer Clean Architecture (Domain → Data → Presentation) with a shared Core module, rather than a feature-first structure (`features/notes/`, `features/insights/`).

### Context

Flutter projects commonly organize by feature. This works well for small teams where each feature is entirely vertical (owns its own DB schema, API calls, and UI). NoteAI has a strong horizontal concern that cuts across all features: the AI routing engine and Budget Guardian must be accessible to every screen, cannot be owned by any single feature, and must be independently testable.

### Rationale

**Testability above all else.** The Domain layer has zero Flutter dependencies — no imports of `package:flutter`, `package:isar`, or `package:google_generative_ai`. This is enforced by convention, verified by the layer dependency rule (inner layers never import outer layers). Every use case (`SummarizeNoteUseCase`, `GenerateInsightsUseCase`) and domain entity (`Note`, `AiUsage`) can be unit-tested with plain `dart test` and zero mocking of frameworks.

**Replaceability is not theoretical.** During development, `NoteModel` was refactored from storing embeddings as a CSV string (`embeddingsJson: String?`) to Isar's native `List<double>`. Because the domain `Note` entity and all use cases only ever interacted with `Note.embeddings: List<double>?`, the schema change required modifications exclusively in `NoteModel` (Data layer) and `IsarDataSource`. Zero domain code changed.

**Readability for reviewers.** A senior engineer unfamiliar with this codebase can orient themselves in seconds: `domain/` = what the app does, `data/` = how it stores and fetches things, `presentation/` = how it looks. The architecture communicates intent before reading a single line of code.

### Trade-offs accepted

More boilerplate at the boundary. Converting `NoteModel` (Isar) to `Note` (domain) requires explicit `fromEntity()` and `toEntity()` methods on every model. This is intentional — the boundary is the feature, not the friction. The overhead is approximately 20–30 lines per model, paid once. The benefit is architectural isolation paid back on every future change.

---

## ADR-002: Riverpod 2.x with Code Generation over BLoC or setState

**Status:** Accepted
**Decision date:** Phase 1

### Decision

All state management uses Riverpod 2.x with `@riverpod` code generation annotations. Manual provider declarations (`Provider(...)`, `FutureProvider(...)`) are forbidden except where code generation cannot apply.

### Context

The project required state management that could handle async initialization (Isar database, Gemini API key loading), long-lived singletons (`AIOrchestrator`, `UsageRepository`), and ephemeral per-screen action states (loading / success / error for AI calls). Three options were evaluated: `setState`, BLoC, and Riverpod.

### Rationale

**Compile-time safety.** `@riverpod` generates typed provider references (e.g., `aiOrchestratorProvider`, `insightsNotifierProvider`). Accessing a provider that does not exist, or watching it with the wrong type, is a compile error. BLoC and manual Riverpod declarations push these errors to runtime.

**Explicit dependency graph.** The provider graph for AI routing is a directed acyclic graph:

```
gemmaDataSourceProvider
geminiDataSourceProvider
    └── aiRepositoryProvider
usageRepositoryProvider
    └── aiOrchestratorProvider
            └── summarizeNotifierProvider
            └── extractTasksNotifierProvider
            └── changeToneNotifierProvider
            └── insightsNotifierProvider
```

Every dependency is declared via `ref.watch(...)` — the graph is readable in `ai_provider.dart` without tracing function calls through an event system. In BLoC, this same graph would require injection through constructor parameters across five separate Bloc classes.

**Less ceremony for equivalent behavior.** BLoC requires an Event class, a State class, and a Bloc class for every interaction. `InsightsNotifier` achieves the same state machine (`AsyncLoading → AsyncData / AsyncError`) in a single `@riverpod class` with one `build()` method and one `generateInsights()` method.

**Lifecycle management is explicit.** `@Riverpod(keepAlive: true)` marks singletons (repositories, the orchestrator). `StateNotifierProvider.autoDispose` marks action notifiers that should reset when the editor screen is popped — preventing stale AI results appearing on re-entry.

### Trade-offs accepted

`build_runner` is a build-time dependency. Changing a provider's signature requires regenerating `.g.dart` files. In practice this is a one-command operation (`dart run build_runner build --delete-conflicting-outputs`) that runs in under 30 seconds on this codebase. The correctness guarantee justifies the friction.

---

## ADR-003: Budget Guardian at the domain layer, not the UI layer

**Status:** Accepted
**Decision date:** Phase 3

### Decision

The $10/month cloud AI spend cap is enforced inside `AIOrchestrator.route()` (domain layer) via a call to `UsageRepository.isBudgetExceeded()`, not via guards in UI button `onPressed` handlers.

### Context

Any architecture that places budget enforcement in the UI has a fundamental weakness: every new screen or widget that triggers an AI action must independently remember to check the budget. Forgetting is not a bug the compiler catches. It is a cost overrun that manifests in a billing dashboard.

### How the Budget Guardian works

```
Every AI call
  → AIOrchestrator.route(prompt, task)
      → usageRepository.isBudgetExceeded()
          → getCurrentMonthUsage()  [Isar read]
          → usage.isBudgetExceeded($10.00)
      → if true: _routeToLocalAi() only
      → if false: _routeToCloudAi()
          → GeminiRemoteDataSource.process()
          → TokenCalculator.calculateCost(model, inputTokens, outputTokens)
          → usageRepository.recordApiCall(inputTokens, outputTokens, costUsd)
              → IsarDataSource: Read-Modify-Write (atomic transaction)
```

`AIOrchestrator` is the single entry point for all AI routing. There is no path to a cloud API call that does not pass through this gate. Adding a new AI feature requires calling `orchestrator.route()`, which automatically inherits the budget check.

### Fail-safe behavior

`isBudgetExceeded()` returns `false` (permissive) when the Isar read fails. This is a deliberate product decision: a database error should not block the user from using the app. The risk (a small overage during a transient DB error) is accepted over the alternative (the app becoming non-functional due to an infrastructure hiccup).

### Cost calculation

Token estimation uses the industry-standard 4-characters-per-token heuristic for English text (`TokenCalculator.estimateTokens` = `text.length / 4` rounded up). This is intentionally conservative — it over-counts by approximately 10–20% — so the app errs on the side of staying under the cap.

Pricing constants are centralized in `AppConstants` and `TokenCalculator`. When Google updates pricing, a single file changes.

| Model | Input (per 1M tokens) | Output (per 1M tokens) |
|-------|----------------------|------------------------|
| Gemini 1.5 Flash | $0.075 | $0.30 |
| Gemini 1.5 Pro | $1.25 | $5.00 |

### Trade-offs accepted

Usage tracking is per-device, not per-account. A user running the app on two phones has two independent $10 caps. For a portfolio app with a zero-cost backend, this is the correct trade-off. A production multi-device app would require a backend usage ledger.

---

## ADR-004: Selective Intelligence — on-device vs cloud AI routing

**Status:** Accepted
**Decision date:** Phase 3

### Decision

`AIOrchestrator` routes AI tasks between on-device processing (free) and Gemini API (paid) based on two signals: task type and prompt character length. The threshold is 500 characters (`AppConstants.localAiPromptThreshold`).

### Routing criteria

```dart
bool _isEligibleForLocalAi(AiTask task, String prompt) {
  final isSimpleTask = task == AiTask.summarize || task == AiTask.extractTasks;
  final isShortPrompt = prompt.length < AppConstants.localAiPromptThreshold;
  return isSimpleTask && isShortPrompt;
}
```

Tasks never eligible for local AI: `AiTask.changeTone`, `AiTask.generateInsights`, `AiTask.generateEmbedding`.

### Rationale for the 500-character threshold

Sub-500 character prompts correspond to roughly 125 tokens — a single paragraph. This is the reliable operating range for extractive and rule-based algorithms. Content beyond this length typically requires understanding across multiple paragraphs, which benefits from the larger context window of a generative model.

### Three motivations for local AI

**Cost.** A user who summarizes 50 short notes per day would consume approximately 6,250 tokens/day × 30 days = 187,500 tokens/month as input to Gemini Flash. At $0.075/1M tokens, that is $0.014/month — negligible. However, combined with insights generation (Gemini Pro) and tone-changing, local routing for simple tasks keeps the realistic monthly total comfortably under $2.00 rather than approaching $10.00.

**Privacy.** On-device processing means the user's note content never leaves the device for simple tasks. This is a meaningful privacy guarantee for a notes application.

**Offline resilience.** Summaries and task extraction work without a network connection.

### Current state of on-device AI

`GemmaDataSourceImpl.isAvailable()` returns `false` because `flutter_gemma` is in early release and Android AICore availability varies significantly by device and Android version. The fallback is a pure-Dart extractive summarization algorithm that:

- Selects the top 2 sentences by a position-weighted score (first sentence 2x, last sentence 1.5x, others 1x) plus a word-count weight.
- Extracts task items by matching bullet-point patterns (`[-•*✓□]` and numbered lists) using a multiline regex.
- Falls back to imperative sentence fragments when no structured list is found.

This fallback produces useful, deterministic results at zero cost and zero latency on all platforms. It will be replaced by real Gemma Nano inference once `flutter_gemma` reaches broad Android device coverage.

### Trade-offs accepted

The routing heuristic is intentionally simple (two boolean conditions). A more sophisticated router could use a pre-computed complexity score, sentence count, or semantic density. The added complexity would require its own testing and maintenance budget that is not justified for a portfolio app at this scale.

---

## ADR-005: Isar 3.x over SQLite (sqflite / drift) or Hive

**Status:** Accepted
**Decision date:** Phase 1

### Decision

Isar 3.x is used as the sole local persistence layer for both `NoteModel` and `AiUsageModel`.

### Context

Three local storage options were evaluated: Isar, SQLite (via `drift` or `sqflite`), and Hive.

### Rationale

**Isar over SQLite.** SQLite via `drift` would require:
- Explicit table schema definitions in SQL or Drift's DSL
- Migration scripts for every schema change
- Row-to-object mapping code (Drift generates this, but adds cognitive overhead)

Isar handles schema evolution automatically for non-breaking changes. Dart classes annotated with `@collection` are the schema. The migration between `embeddingsJson: String?` and `embeddings: List<double>?` required zero migration code — Isar reindexed the collection on first open after the schema change.

**Isar over Hive.** Hive is a key-value store. Filtering notes by category (`category == 'Work'`) or querying usage by month (`month == 3 AND year == 2026`) requires loading all records into memory and filtering in Dart. Isar supports native indexed queries for both cases:
- `NoteModel` has `@Index() category` for O(1) category filtering.
- `NoteModel` has `@Index(type: IndexType.value) updatedAt` for sorted queries without full scans.
- `AiUsageModel` supports month+year filter for the Budget Guardian's monthly rollup.

**Native `List<double>` support.** Isar 3.x stores `List<double>` natively. This was the deciding technical detail for the embeddings field: storing a 768-dimensional embedding vector (Gemini text-embedding-004 output) as a CSV string (`embeddingsJson`) would require serialization/deserialization on every read. Isar reads it as a typed Dart list.

### Trade-offs accepted

Isar requires `isar_generator` and `build_runner`, adding to the code generation pipeline already required by Riverpod. This is a fixed one-time setup cost. The `pubspec.yaml` documents both requirements with explanatory comments so that any developer joining the project understands the build step.

---

## ADR-006: flutter_animate over manual AnimationController

**Status:** Accepted
**Decision date:** Phase 2

### Decision

All UI animations use the `flutter_animate` package rather than manual `AnimationController` + `Tween` + `AnimatedBuilder` chains.

### Context

The InsightsScreen requires 6 independently timed entrance animations (budget chip, mood card, section headers, donut chart, stat cards, highlight cards with per-card stagger). Each animation requires fade-in and slide-up with different delays and curves.

### Rationale

The declarative API is the specification. Animations in `InsightsScreen` read as:

```dart
MoodTrackerCard(...)
  .animate(delay: 100.ms)
  .fadeIn(duration: 400.ms, curve: Curves.easeOut)
  .slideY(begin: 0.2, end: 0, duration: 400.ms)
```

Each widget's animation is self-contained and co-located with the widget it animates. The stagger for `AiHighlightCard` is implemented by passing `staggerIndex` to the widget, which computes its own delay (`(400 + staggerIndex * 80) ms`). No `TickerProvider` mixin, no `initState` override, no `dispose` call.

The equivalent manual implementation using `AnimationController` would require:
- A `SingleTickerProviderStateMixin` or `TickerProviderStateMixin` per widget that animates
- Separate `late final Animation<double>` fields for opacity and offset
- `initState` to initialize controllers and set forward
- `dispose` to clean up controllers
- `AnimatedBuilder` wrapping each widget

For 6 independently-timed animations across one screen, that is approximately 150–200 lines of lifecycle boilerplate replacing approximately 20 lines of declarative `flutter_animate` chains.

**Shimmer loading** is a single chain:
```dart
Container(...).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms, ...)
```

A manual shimmer implementation requires a `LinearGradient` animated across the widget with a looping `AnimationController`. `flutter_animate` makes this a one-liner.

### Trade-offs accepted

`flutter_animate` is a third-party dependency. For production apps with highly custom or performance-critical animations (custom shaders, complex physics), dropping to `AnimationController` gives more control. For a portfolio app where animation code is also read by reviewers, the declarative API is the correct choice: it communicates intent without animation framework expertise.

---

## ADR-007: Agent-based development as a software architecture decision

**Status:** Accepted
**Decision date:** Project inception

### Decision

The application was built using 5 specialized AI agents, each assigned a bounded context. Agents were prohibited from modifying code outside their context boundary.

### The agent team

| Agent | Bounded Context | Key outputs |
|-------|----------------|-------------|
| `clean-arch-riverpod-architect` | Data layer, Domain contracts, Isar schemas, Riverpod DI | Repositories, models, providers, IsarDataSource |
| `flutter-ui-architect` | Widget decomposition, animations, Riverpod UI binding | HomeScreen, EditorScreen, 9 atomic widgets |
| `material3-ai-insights-designer` | Analytics dashboard, fl_chart, Material 3 Dynamic Color | InsightsScreen, MoodTrackerCard, TopicDonutChart |
| `mobile-ai-selective-intelligence` | AIOrchestrator, Gemini/Gemma integration, TokenCalculator | AIOrchestrator, GeminiRemoteDataSource, GemmaDataSourceImpl |
| `flutter-qa-devops-specialist` | Code quality, CI, security, `flutter analyze` | Clean lint baseline, .gitignore, CI pipeline |

### Why this mirrors professional software development

This is how senior engineers design systems for parallel team execution: they identify bounded contexts with clear interfaces, assign specialized ownership, and communicate through contracts rather than implementation.

The domain repository interfaces (`NoteRepository`, `AiRepository`, `UsageRepository`) are the API contracts between agents — exactly the same role as service interfaces in a microservices architecture. The UI agent never imported `IsarDataSource` directly, just as a frontend team should never reach into a database. The AI routing agent never modified widget code, just as a backend team should not own frontend templates.

**Observed benefit: zero inter-agent breakage.** Each phase ended with `flutter analyze → 0 issues` before the next agent began. This is the same discipline as requiring a green CI pipeline before merging a pull request. The architectural boundary was the enforcement mechanism, not code review.

**Conway's Law in practice.** The system's module structure mirrors the agent team's structure: one module per bounded context, communicating through well-defined interfaces. This was not an accident — the agent boundaries were defined to produce the architecture, not the other way around.

### Trade-offs accepted

Strict boundary enforcement introduces coordination overhead. When the AI routing agent needed a new field on `Note` (the `embeddings: List<double>?` field for semantic search), a formal handoff was required: the domain agent added the field, regenerated Isar, and the AI agent consumed it. In a solo developer workflow this would be a single commit. The overhead is the cost of the discipline — and the discipline is what makes the architecture legible to the next engineer.

---

## ADR-008: Vercel proxy over direct Gemini API calls from the device

**Status:** Accepted
**Decision date:** Post-Phase 4

### Decision

`GeminiRemoteDataSource` sends all Gemini API requests to a Vercel serverless function rather than calling `generativelanguage.googleapis.com` directly. The proxy forwards the request and returns the response. The app authenticates to the proxy with a shared secret (`VERCEL_API_SECRET`), not with the Google API key.

### Context

The original implementation called the Gemini API directly from the app using a key loaded from `.env` via `flutter_dotenv`. This works for local development but has a critical production problem: API keys embedded in a Flutter app — even loaded at runtime from an asset file — can be extracted from the APK with standard tooling (`apktool`, `jadx`). A leaked Gemini key has no per-device or per-user scope; it grants full API access billed to the key owner.

### Rationale

**The API key never leaves the server.** The Vercel function holds the Gemini key in an environment variable set via the Vercel dashboard. The key is never present in the Flutter build artifacts. An attacker who decompiles the APK finds only the proxy URL and the shared secret — the secret can be rotated without a new app release, and the proxy can be taken down instantly.

**Rate limiting and abuse prevention are centralized.** The proxy can enforce per-IP or per-user request limits independent of the client. A compromised shared secret can be rotated server-side. A compromised Gemini key in the direct-call architecture would require revoking and reissuing the key, auditing all usage, and potentially disputing fraudulent charges.

**The client-side architecture is unchanged.** `GeminiRemoteDataSource` makes an HTTP POST with the same prompt payload — only the URL and an extra `Authorization` header change. `AIOrchestrator`, all use cases, and all providers are unaware of the proxy. The abstraction boundary absorbs the infrastructure change.

### Trade-offs accepted

The Vercel proxy adds one network hop (~20–80ms typical cold start latency on Vercel Edge). For a notes app where AI actions take 1–5 seconds, this latency is imperceptible. The trade-off is unambiguously correct: marginal latency for meaningful security.

The proxy is a backend dependency. If the Vercel deployment is down, cloud AI is unavailable. The `AIOrchestrator` handles this as a network error and falls back to local AI for eligible tasks. For ineligible tasks (change tone, generate insights), the UI surfaces an error state with a retry button.

---

## ADR-009: New generative tasks (Expand, Fix Grammar, Translate, Format) route exclusively to Gemini Flash

**Status:** Accepted
**Decision date:** Post-Phase 4

### Decision

Four AI tasks added after the initial architecture — `AiTask.expand`, `AiTask.fixGrammar`, `AiTask.translate`, `AiTask.formatText` — always route to Gemini 1.5 Flash. They are never eligible for local AI and never escalate to Gemini Pro.

### Rationale

**These tasks require generative capability, not deep semantic understanding.** Summarization and task extraction can be approximated with rule-based Dart code (extractive fallback). Expand, Fix Grammar, Translate, and Format require a generative model — there is no deterministic algorithm that reliably rewrites prose or translates to 10 languages. Local AI is not an option.

**Flash is sufficient for fluency-level tasks.** Gemini Pro's advantage over Flash is in multi-step reasoning, complex instruction following, and deep analytical tasks. These four tasks are fluency operations: produce natural, grammatically correct text in response to a clear prompt. Flash handles them correctly at 17x lower cost ($0.075/1M input vs $1.25/1M input for Pro).

**Gemini Pro is reserved for tasks that need it.** `AiTask.generateInsights` and `AiTask.changeTone` use Pro. Insights analysis requires synthesizing patterns across up to 20 notes simultaneously — a reasoning task where Pro's quality improvement is measurable. Restricting Pro to these two tasks keeps the monthly cost estimate realistic while preserving quality where it matters.

**The AiTask enum is the routing table.** Adding a new task type requires one addition to `AiTask` and one branch in `_routeToCloudAi()`. The routing decision is co-located with the task definition, not scattered across feature files.

### Trade-offs accepted

Flash model quality is occasionally lower than Pro for nuanced rewriting. In practice, for Fix Grammar and Format Text, this difference is not user-perceptible. For Translate, Flash performs well across the 10 supported languages for common use cases. If a future use case requires Pro-quality translation (legal documents, literary text), the routing enum makes this a one-line change.

---

## ADR-010: JSON file persistence for Insights History over a new Isar collection

**Status:** Accepted
**Decision date:** Post-Phase 5

### Decision

The Insights History (displayed in `FoldersScreen`) is persisted as a JSON file on the device filesystem via `path_provider`, not as a new Isar collection.

### Context

Every time the user generates insights, the resulting `InsightsData` is timestamped and stored so they can compare how their productivity and mood evolve over time. The stored data is a list of snapshots, displayed in reverse-chronological order.

### Rationale

**The access pattern does not justify a database.** Isar collections earn their complexity through indexed queries — filtering notes by category, querying usage by month. Insight snapshots have no such requirements. The only operations are append (add a new snapshot) and read-all (load the list for display). A JSON file read with `dart:io` and decoded with `dart:convert` handles both operations with zero additional dependencies.

**Isar schema evolution has overhead.** Adding a new Isar collection requires a new `@collection` class, a new generated `.g.dart` file, a new `build_runner` run, and the collection registered in `Isar.open()`. For a list of timestamped JSON blobs, this overhead is disproportionate.

**The domain entity is already JSON-serializable.** `InsightsData` uses `json_serializable` (via `freezed`). Serialization to disk is `jsonEncode(insightsData.toJson())`. Deserialization is `InsightsData.fromJson(jsonDecode(raw))`. There is no impedance mismatch between the domain object and the persistence format.

### Trade-offs accepted

A JSON file is not ACID-compliant. A crash mid-write could corrupt the file. This risk is mitigated by write strategy: the provider writes the full new list atomically (build the new list in memory, then write the file once) rather than appending. The worst case is losing the most recent snapshot — acceptable for a history feature compared to the complexity of a transactional write with a rollback mechanism.

File size grows unbounded. This is addressed by capping the history at the most recent 50 snapshots. At approximately 2–5 KB per snapshot (compressed JSON), 50 snapshots is roughly 100–250 KB — negligible on modern devices.

---

## ADR-011: SharedPreferences over Isar for user settings

**Status:** Accepted
**Decision date:** Post-Phase 5

### Decision

User preferences (theme mode, budget cap, warning threshold, default translation language, notes-to-analyze count, default category, confirm-before-delete toggle) are stored in `SharedPreferences`, not in an Isar collection.

### Rationale

**Settings are key-value pairs, not relational data.** Isar exists to solve problems that key-value stores cannot: typed queries, indexed filtering, sorted reads, and multi-record transactions. Settings have none of these requirements. `SharedPreferences` is the platform-native key-value store for Flutter apps and is the correct tool.

**The provider interface isolates the implementation.** `settingsProvider` exposes a `SettingsState` object with typed fields and a `copyWith` method. Consumers — `InsightsNotifier`, `AIOrchestrator`, UI widgets — interact with `SettingsState`, not with `SharedPreferences` directly. Replacing `SharedPreferences` with a different backend (e.g., encrypted storage via `flutter_secure_storage`) requires changing one file.

**Startup latency is predictable.** `SharedPreferences` loads all keys from disk once during app startup. Subsequent reads are synchronous in-memory lookups. An Isar query for settings would be asynchronous on every access — adding unnecessary complexity and `await` chains to code that reads a boolean.

### Trade-offs accepted

`SharedPreferences` has no type safety at the storage layer — values are stored as `dynamic` and cast on read. This risk is contained inside `SettingsProvider`, which is the only class that reads from and writes to `SharedPreferences`. All downstream consumers receive the typed `SettingsState` object. A misconfigured key (wrong type) would surface as an exception inside the provider on app startup — detectable immediately in development.
