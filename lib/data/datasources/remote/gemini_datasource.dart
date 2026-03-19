// ============================================================
// [Data Layer] Gemini Remote Data Source
//
// Delega todas las llamadas de IA al backend de Vercel (proxy seguro).
// La GEMINI_API_KEY NUNCA vive en el APK — solo en las env vars de Vercel.
//
// Flujo:
//   Flutter → POST https://<vercel-url>/api/ai → Gemini API
//
// La URL del backend y el secret se cargan desde .env via flutter_dotenv.
// ============================================================

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../domain/repositories/ai_repository.dart';

/// Implementación del datasource cloud que llama al proxy de Vercel.
///
/// Singleton — evita instanciar el cliente HTTP múltiples veces.
class GeminiRemoteDataSource {
  GeminiRemoteDataSource._();

  static GeminiRemoteDataSource? _instance;

  static GeminiRemoteDataSource getInstance() =>
      _instance ??= GeminiRemoteDataSource._();

  // ── Config ────────────────────────────────────────────────

  String get _baseUrl =>
      (dotenv.env[ApiConstants.vercelApiUrlEnv] ?? '').trimRight().replaceAll(RegExp(r'/$'), '');

  String get _secret =>
      dotenv.env[ApiConstants.vercelApiSecretEnv] ?? '';

  // ── Public API ────────────────────────────────────────────

  /// Procesa una tarea de IA vía el backend de Vercel.
  ///
  /// Devuelve [CloudAiResult] con el texto generado y métricas de tokens
  /// para que el Budget Guardian pueda registrar el gasto.
  Future<CloudAiResult> process({
    required String prompt,
    required AiTask task,
    Map<String, dynamic>? params,
  }) async {
    final body = <String, dynamic>{
      'prompt': prompt,
      'task': task.name,
      if (params != null) 'params': params,
    };

    final json = await _post(body);

    final text        = json['text']             as String? ?? '';
    final modelUsed   = json['modelUsed']        as String? ?? '';
    final inputTokens = (json['inputTokens']     as num?)?.toInt()    ?? 0;
    final outputTokens= (json['outputTokens']    as num?)?.toInt()    ?? 0;
    final cost        = (json['estimatedCostUsd']as num?)?.toDouble() ?? 0.0;

    if (kDebugMode) {
      debugPrint(
        '[TokenTracker] model=$modelUsed | '
        'in=$inputTokens | out=$outputTokens | '
        'cost=\$${cost.toStringAsFixed(6)}',
      );
    }

    return CloudAiResult(
      text: text,
      modelUsed: modelUsed,
      inputTokens: inputTokens,
      outputTokens: outputTokens,
      estimatedCostUsd: cost,
    );
  }

  /// Genera un vector de embeddings para búsqueda semántica.
  Future<List<double>> generateEmbedding(String text) async {
    final json = await _post({'prompt': text, 'task': 'generateEmbedding'});
    return ((json['embedding'] as List?) ?? [])
        .map((v) => (v as num).toDouble())
        .toList();
  }

  // ── HTTP helper ───────────────────────────────────────────

  Future<Map<String, dynamic>> _post(Map<String, dynamic> body) async {
    if (_baseUrl.isEmpty) {
      throw Exception(
        'VERCEL_API_URL no está configurado en el .env. '
        'Agrega: VERCEL_API_URL=https://tu-proyecto.vercel.app',
      );
    }

    final uri = Uri.parse('$_baseUrl/api/ai');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (_secret.isNotEmpty) 'Authorization': 'Bearer $_secret',
      },
      body: jsonEncode(body),
    ).timeout(
      const Duration(seconds: 30),
      onTimeout: () => throw Exception('Request timeout — el backend tardó más de 30s'),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode != 200) {
      final error = (decoded as Map<String, dynamic>)['error'] ?? 'Unknown error';
      throw Exception('AI API error (${response.statusCode}): $error');
    }

    return decoded as Map<String, dynamic>;
  }
}
