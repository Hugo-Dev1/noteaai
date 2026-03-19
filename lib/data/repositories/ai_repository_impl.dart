// ============================================================
// [Data Layer] AI Repository Implementation
//
// Bridges the domain's [AiRepository] interface to the concrete
// data sources (GemmaDataSource for local, GeminiRemoteDataSource
// for cloud).
//
// This implementation is intentionally thin — all routing intelligence
// lives in [AIOrchestrator] (domain layer). This class only:
//   1. Delegates local requests to [GemmaDataSource]
//   2. Delegates cloud requests to [GeminiRemoteDataSource]
//   3. Surfaces availability errors as exceptions for the Orchestrator
//      to handle (e.g. falling back from local to cloud)
// ============================================================

import '../../core/constants/app_constants.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/local/gemma_datasource.dart';
import '../datasources/remote/gemini_datasource.dart';

/// Concrete implementation of the two-path AI repository.
///
/// Injected into [AIOrchestrator] via Riverpod.
class AiRepositoryImpl implements AiRepository {
  AiRepositoryImpl({
    required this.gemmaDataSource,
    required this.geminiDataSource,
  });

  final GemmaDataSource gemmaDataSource;
  final GeminiRemoteDataSource geminiDataSource;

  @override
  Future<String> processLocal({
    required String prompt,
    required AiTask task,
  }) async {
    final available = await gemmaDataSource.isAvailable();
    if (!available) {
      throw Exception(
        'Local AI (Gemma Nano) is not available on this device. '
        'The model may not be downloaded yet.',
      );
    }
    return gemmaDataSource.process(prompt: prompt, task: task);
  }

  @override
  Future<CloudAiResult> processCloud({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) {
    return geminiDataSource.process(prompt: prompt, task: task, params: params);
  }

  @override
  Future<List<double>> generateEmbedding(String text) {
    return geminiDataSource.generateEmbedding(text);
  }
}
