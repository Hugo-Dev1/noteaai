// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$gemmaDataSourceHash() => r'28761ecda901121739a224aa2d0033505d1a1ab0';

/// Provides the singleton [GemmaDataSource] (on-device AI).
///
/// Copied from [gemmaDataSource].
@ProviderFor(gemmaDataSource)
final gemmaDataSourceProvider = Provider<GemmaDataSource>.internal(
  gemmaDataSource,
  name: r'gemmaDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$gemmaDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef GemmaDataSourceRef = ProviderRef<GemmaDataSource>;
String _$geminiDataSourceHash() => r'b9bd6564250db8ccceef7719d149b4f5d11780c9';

/// Provides the singleton [GeminiRemoteDataSource] (cloud AI).
///
/// Copied from [geminiDataSource].
@ProviderFor(geminiDataSource)
final geminiDataSourceProvider = Provider<GeminiRemoteDataSource>.internal(
  geminiDataSource,
  name: r'geminiDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$geminiDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef GeminiDataSourceRef = ProviderRef<GeminiRemoteDataSource>;
String _$aiRepositoryHash() => r'5441f584228983a4b251cdcefc0e76883e37a28f';

/// Provides [AiRepositoryImpl] wiring both datasources.
///
/// FutureProvider because [usageRepositoryProvider] is async (Isar-backed).
///
/// Copied from [aiRepository].
@ProviderFor(aiRepository)
final aiRepositoryProvider = FutureProvider<AiRepositoryImpl>.internal(
  aiRepository,
  name: r'aiRepositoryProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$aiRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef AiRepositoryRef = FutureProviderRef<AiRepositoryImpl>;
String _$aiOrchestratorHash() => r'739b9f5811b61c4901d3ac3cba871872d83c96ff';

/// Provides the [AIOrchestrator] singleton.
///
/// The Orchestrator is the single entry point for all AI routing decisions.
/// Use cases read this provider via [ref.read(aiOrchestratorProvider.future)].
///
/// Copied from [aiOrchestrator].
@ProviderFor(aiOrchestrator)
final aiOrchestratorProvider = FutureProvider<AIOrchestrator>.internal(
  aiOrchestrator,
  name: r'aiOrchestratorProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$aiOrchestratorHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef AiOrchestratorRef = FutureProviderRef<AIOrchestrator>;
String _$insightsNotifierHash() => r'09e0729a8aae88b574270cb55ca3ee884cca8bc4';

/// Manages the AI insights dashboard state.
///
/// Uses @riverpod AsyncNotifier so the generated provider exposes
/// [AsyncValue<InsightsData>] — the UI pattern-matches on loading/error/data
/// without any manual state management boilerplate.
///
/// Initial state: [InsightsData.mock()] — instant render with no loading spinner.
/// User-triggered refresh: calls [generateInsights()] → real Gemini Pro call.
///
/// Copied from [InsightsNotifier].
@ProviderFor(InsightsNotifier)
final insightsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<InsightsNotifier, InsightsData>.internal(
  InsightsNotifier.new,
  name: r'insightsNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$insightsNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$InsightsNotifier = AutoDisposeAsyncNotifier<InsightsData>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
