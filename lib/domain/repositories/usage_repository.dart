// ============================================================
// [Domain Layer] UsageRepository — Interfaz Abstracta
//
// Define el CONTRATO para rastrear el uso de la API de IA y hacer
// cumplir el límite mensual de presupuesto (feature Budget Guardian).
//
// Por qué un repositorio dedicado para usage?
// Principio de Responsabilidad Única: separar el rastreo de uso de la
// persistencia de notas e inferencia de IA mantiene cada repositorio
// enfocado. También permite testear la lógica del Budget Guardian de forma
// aislada sin tocar notas ni modelos de IA.
//
// FASE 2: Se agrega el enum [BudgetStatus] aquí (capa Domain) porque
// representa un estado de negocio puro — no una preocupación de UI ni
// de datos. Vive en Domain para que tanto los Use Cases como la capa
// de Presentation puedan importarlo sin violar las reglas de dependencia.
// ============================================================

import '../entities/ai_usage.dart';
import '../failures/failures.dart';

/// Estados posibles del presupuesto mensual de IA.
///
/// Definido en Domain porque es una regla de negocio:
/// el límite de $10/mes es independiente de la UI o la DB.
enum BudgetStatus {
  /// El gasto está por debajo del umbral de advertencia. IA en la nube disponible.
  ok,

  /// El gasto está entre $8 y $10. IA disponible pero el usuario recibe advertencia.
  warning,

  /// El gasto alcanzó $10. IA en la nube BLOQUEADA. Forzar IA local (Gemma Nano).
  blocked,
}

/// Contrato para rastrear el uso de IA y aplicar el límite de $10/mes.
///
/// Implementado por [UsageRepositoryImpl] en la capa de datos.
/// Consumido por [AiRepositoryImpl] y los providers de presentación
/// antes de cualquier llamada a Gemini.
abstract interface class UsageRepository {
  /// Retorna el registro de [AiUsage] para el mes de calendario actual.
  ///
  /// Crea y persiste un nuevo registro si no existe para este mes.
  Future<({AiUsage? usage, Failure? failure})> getCurrentMonthUsage();

  /// Incrementa los contadores de uso tras una llamada exitosa a la API de Gemini.
  ///
  /// [inputTokens] y [outputTokens] son reportados por el SDK de Gemini
  /// en [GenerateContentResponse.usageMetadata].
  Future<Failure?> recordApiCall({
    required int inputTokens,
    required int outputTokens,
    required double costUsd,
  });

  /// Retorna true si el límite mensual de presupuesto ha sido alcanzado.
  ///
  /// Se llama ANTES de cada solicitud a IA en la nube para decidir el routing.
  /// Si retorna true, la solicitud se redirige a Gemma Nano local.
  Future<bool> isBudgetExceeded();

  /// Retorna el [BudgetStatus] completo con los 3 estados diferenciados.
  ///
  /// A diferencia de [isBudgetExceeded()] (bool), este método distingue:
  ///   - [BudgetStatus.ok]      → spend < $8.00
  ///   - [BudgetStatus.warning] → $8.00 <= spend < $10.00
  ///   - [BudgetStatus.blocked] → spend >= $10.00
  ///
  /// Usado por [budgetStatusProvider] para mostrar el estado correcto en la UI.
  Future<BudgetStatus> canUseCloudAI();

  /// Retorna el historial de uso para los últimos [months] meses.
  Future<({List<AiUsage> history, Failure? failure})> getUsageHistory(
    int months,
  );
}
