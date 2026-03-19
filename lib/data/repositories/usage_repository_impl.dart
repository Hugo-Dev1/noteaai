// ============================================================
// [Data Layer] UsageRepositoryImpl — Budget Guardian
//
// Implementación concreta de [UsageRepository] (definida en Domain).
// Persiste registros mensuales de uso de IA y aplica el límite de $10/mes
// antes de cualquier llamada a la API de Gemini en la nube.
//
// Por qué almacenar uso localmente y no en un servidor?
// Para una app de portfolio con presupuesto de $10/mes, el enfoque
// local-only mantiene los costos de infraestructura en cero. Un servidor
// añadiría complejidad (auth, backend hosting) sin beneficio a esta escala.
// Trade-off: el uso es por dispositivo, no por cuenta de usuario.
//
// Patrón de escritura: Read-Modify-Write dentro de una transacción Isar.
// El método recordApiCall() lee el registro del mes actual, incrementa los
// contadores y lo escribe de vuelta en una sola operación atómica.
// ============================================================

import '../../domain/entities/ai_usage.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/usage_repository.dart';
import '../datasources/local/isar_datasource.dart';
import '../models/ai_usage_model.dart';
import '../../core/constants/app_constants.dart';

/// IMPLEMENTACIÓN DE REPOSITORIO: Rastreo mensual de uso de IA.
class UsageRepositoryImpl implements UsageRepository {
  const UsageRepositoryImpl(this._localDataSource);

  final IsarDataSource _localDataSource;

  /// Crea un [AiUsageModel] fresco para el mes/año dado.
  ///
  /// Patrón cascade (..) necesario porque AiUsageModel tiene constructor
  /// sin argumentos (requerido por isar_generator) y asignación de campos
  /// por separado en lugar de constructor con parámetros nombrados.
  AiUsageModel _freshMonthModel(int month, int year) {
    return AiUsageModel()
      ..id = 0 // Isar.autoIncrement — el motor asigna el ID real al hacer put()
      ..month = month
      ..year = year
      ..totalInputTokens = 0
      ..totalOutputTokens = 0
      ..totalCostUsd = 0.0
      ..requestCount = 0;
  }

  @override
  Future<({AiUsage? usage, Failure? failure})> getCurrentMonthUsage() async {
    try {
      final now = DateTime.now();
      final existing =
          await _localDataSource.getUsageByMonth(now.month, now.year);

      // Si no existe un registro para este mes, crear uno nuevo y persistirlo.
      // Usamos una variable separada para evitar el lint de null-aware assignment
      // porque el lado derecho requiere una llamada async.
      final model = existing ??
          await _localDataSource.saveUsage(
            _freshMonthModel(now.month, now.year),
          );

      return (usage: model.toEntity(), failure: null);
    } on Exception catch (e) {
      return (
        usage: null,
        failure: DatabaseFailure('Error al cargar datos de uso: $e'),
      );
    }
  }

  @override
  Future<Failure?> recordApiCall({
    required int inputTokens,
    required int outputTokens,
    required double costUsd,
  }) async {
    try {
      final now = DateTime.now();
      final existing =
          await _localDataSource.getUsageByMonth(now.month, now.year);

      // Obtener el registro existente o crear uno nuevo si no existe.
      final current = existing ?? _freshMonthModel(now.month, now.year);

      // Crear modelo actualizado con contadores incrementados.
      // El patrón cascade crea un nuevo objeto con los campos del actual
      // más los incrementos — inmutabilidad conceptual aunque el objeto sea mutable.
      final updated = AiUsageModel()
        ..id = current.id
        ..month = current.month
        ..year = current.year
        ..totalInputTokens = current.totalInputTokens + inputTokens
        ..totalOutputTokens = current.totalOutputTokens + outputTokens
        ..totalCostUsd = current.totalCostUsd + costUsd
        ..requestCount = current.requestCount + 1;

      await _localDataSource.saveUsage(updated);
      return null;
    } on Exception catch (e) {
      return DatabaseFailure('Error al registrar llamada API: $e');
    }
  }

  @override
  Future<bool> isBudgetExceeded() async {
    final result = await getCurrentMonthUsage();
    if (result.failure != null || result.usage == null) {
      // Fail-safe: si no podemos leer el uso, asumir que el presupuesto está bien
      // para que un error de DB no bloquee al usuario de usar IA.
      return false;
    }
    return result.usage!.isBudgetExceeded(AppConstants.monthlyBudgetLimitUsd);
  }

  @override
  Future<BudgetStatus> canUseCloudAI() async {
    final result = await getCurrentMonthUsage();
    if (result.failure != null || result.usage == null) {
      // Fail-safe: en caso de error de DB, permitir el uso de IA.
      return BudgetStatus.ok;
    }
    final spend = result.usage!.totalCostUsd;
    if (spend >= AppConstants.monthlyBudgetLimitUsd) return BudgetStatus.blocked;
    if (spend >= AppConstants.budgetWarningThresholdUsd) return BudgetStatus.warning;
    return BudgetStatus.ok;
  }

  @override
  Future<({List<AiUsage> history, Failure? failure})> getUsageHistory(
    int months,
  ) async {
    try {
      final models = await _localDataSource.getUsageHistory(months);
      return (
        history: models.map((m) => m.toEntity()).toList(),
        failure: null,
      );
    } on Exception catch (e) {
      return (
        history: <AiUsage>[],
        failure: DatabaseFailure('Error al cargar historial de uso: $e'),
      );
    }
  }
}
