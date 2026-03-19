// ============================================================
// [Data Layer] AiUsageModel — Isar Collection (DTO)
//
// Registra el consumo mensual acumulado de la API de Gemini para
// el sistema Budget Guardian. Diseño deliberado: un registro por
// mes/año (no uno por llamada) para minimizar escrituras en disco
// y simplificar las consultas de agregación.
//
// FASE 2: Activadas anotaciones @collection de Isar.
// Se añade @CompositeIndex(month, year) para lookups O(1) del mes actual
// sin necesidad de escanear toda la colección.
//
// Después de modificar esta clase, ejecutar:
//   dart run build_runner build --delete-conflicting-outputs
// ============================================================

import 'package:isar/isar.dart';
import '../../domain/entities/ai_usage.dart';

// Archivo generado por Isar code generation. No editar manualmente.
part 'ai_usage_model.g.dart';

/// DATA TRANSFER OBJECT: Registro mensual de uso de la API de Gemini.
///
/// Patrón de diseño: Aggregate Root mensual. En lugar de registrar
/// cada llamada individualmente (alto overhead de escritura), acumulamos
/// tokens y costo en un único registro por mes. El método [recordApiCall]
/// en el repositorio hace un read-modify-write atómico dentro de una
/// transacción Isar.
///
/// Trade-off: perdemos granularidad por llamada individual, pero ganamos
/// queries más simples y menor presión en el motor de almacenamiento.
@collection
class AiUsageModel {
  // Constructor sin argumentos requerido por isar_generator.
  // Ver nota en NoteModel — mismo patrón de deserialización.
  AiUsageModel();

  // ── Isar Primary Key ─────────────────────────────────────────
  Id id = Isar.autoIncrement;

  // ── Dimensiones de facturación ────────────────────────────────
  /// Mes de facturación (1–12).
  /// El índice compuesto (month + year) permite lookup O(log n) del mes actual
  /// sin escanear toda la tabla. unique: true garantiza exactamente un registro
  /// por mes/año — el repositorio hace upsert, no insert duplicado.
  @Index(composite: [CompositeIndex('year')], unique: true, replace: true)
  late int month;

  /// Año de facturación (ej. 2025). Parte del índice compuesto con [month].
  late int year;

  // ── Contadores acumulados ─────────────────────────────────────
  /// Tokens de entrada enviados a Gemini API este mes.
  late int totalInputTokens;

  /// Tokens de salida recibidos de Gemini API este mes.
  late int totalOutputTokens;

  /// Costo estimado en USD basado en precios de Gemini 1.5.
  /// Calculado por [AiRepositoryImpl] usando [AppConstants] pricing constants.
  late double totalCostUsd;

  /// Número total de llamadas a Gemini API este mes.
  late int requestCount;

  // ── Conversion Methods ──────────────────────────────────────

  /// Crea un [AiUsageModel] desde una entidad de dominio [AiUsage].
  factory AiUsageModel.fromEntity(AiUsage entity) {
    return AiUsageModel()
      ..id = entity.id == 0 ? Isar.autoIncrement : entity.id
      ..month = entity.month
      ..year = entity.year
      ..totalInputTokens = entity.totalInputTokens
      ..totalOutputTokens = entity.totalOutputTokens
      ..totalCostUsd = entity.totalCostUsd
      ..requestCount = entity.requestCount;
  }

  /// Convierte este [AiUsageModel] a una entidad de dominio [AiUsage].
  AiUsage toEntity() {
    return AiUsage(
      id: id,
      month: month,
      year: year,
      totalInputTokens: totalInputTokens,
      totalOutputTokens: totalOutputTokens,
      totalCostUsd: totalCostUsd,
      requestCount: requestCount,
    );
  }
}
