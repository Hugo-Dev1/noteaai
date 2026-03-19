// ============================================================
// [Data Layer] NoteModel — Isar Collection (DTO)
//
// Maps between the Isar database schema and the domain [Note] entity.
//
// FASE 2: Se activaron las anotaciones @collection de Isar.
// El campo embeddingsJson (String?) se reemplaza por embeddings (List<double>?)
// porque Isar 3.x soporta List<double> nativamente, eliminando la necesidad
// de serialización manual a CSV.
//
// Por qué un Model separado del Entity?
// El Model es el único punto que conoce los detalles de almacenamiento
// (anotaciones Isar, índices). El Entity del dominio permanece
// completamente limpio de dependencias de infraestructura.
//
// Después de modificar esta clase, ejecutar:
//   dart run build_runner build --delete-conflicting-outputs
// ============================================================

import 'package:isar/isar.dart';
import '../../domain/entities/note.dart';

// Archivo generado por Isar code generation. No editar manualmente.
part 'note_model.g.dart';

/// DATA TRANSFER OBJECT: Puente entre Isar y la entidad [Note] del dominio.
///
/// La anotación @collection instruye a isar_generator que cree el schema
/// IsarCollection<NoteModel> en note_model.g.dart. Isar usa el campo [id]
/// (tipo Id = int) como clave primaria auto-incremental cuando su valor
/// es Isar.autoIncrement.
@collection
class NoteModel {
  // Constructor sin argumentos requerido por isar_generator.
  // Isar instancia los objetos internamente durante la deserialización
  // usando este constructor, luego asigna campos individualmente.
  NoteModel();

  // ── Isar Primary Key ─────────────────────────────────────────
  /// Clave primaria auto-incremental gestionada por Isar.
  /// Isar.autoIncrement (-9223372036854775808) es el centinela que
  /// indica al motor que asigne el próximo ID disponible.
  Id id = Isar.autoIncrement;

  // ── Campos de contenido ──────────────────────────────────────
  late String title;
  late String content;

  /// Indexado para filtrado O(1) por categoría en la pantalla principal.
  /// @Index reduce búsquedas lineales a lookups de árbol B en Isar.
  @Index()
  late String category;

  late DateTime createdAt;

  /// Indexado descendente para ordenar por más reciente sin scan completo.
  @Index(type: IndexType.value)
  late DateTime updatedAt;

  /// Resumen generado por IA. Null hasta que el usuario solicita resumir.
  String? summary;

  /// Vector de embeddings para búsqueda semántica.
  /// Isar 3.x soporta List<double> nativamente — no requiere serialización CSV.
  /// Generado por Gemini text-embedding-004 o MediaPipe TextEmbedder.
  List<double>? embeddings;

  /// Tags definidos por el usuario y extraídos por IA para categorización.
  List<String> tags = [];

  // ── Conversion Methods ──────────────────────────────────────

  /// Crea un [NoteModel] desde una entidad de dominio [Note].
  ///
  /// Usado al persistir datos en Isar. Todos los detalles de serialización
  /// viven aquí, nunca en el código de dominio. El patrón factory con
  /// cascade (..) es el idioma estándar para Isar porque el @collection
  /// requiere un constructor sin argumentos (generado por Isar).
  factory NoteModel.fromEntity(Note entity) {
    return NoteModel()
      ..id = entity.id == 0 ? Isar.autoIncrement : entity.id
      ..title = entity.title
      ..content = entity.content
      ..category = entity.category
      ..createdAt = entity.createdAt
      ..updatedAt = entity.updatedAt
      ..summary = entity.summary
      ..embeddings = entity.embeddings
      ..tags = List<String>.from(entity.tags);
  }

  /// Convierte este [NoteModel] a una entidad de dominio [Note].
  ///
  /// Usado al leer desde Isar para pasar a la capa de dominio.
  /// Los detalles de infraestructura se resuelven aquí.
  Note toEntity() {
    return Note(
      id: id,
      title: title,
      content: content,
      category: category,
      createdAt: createdAt,
      updatedAt: updatedAt,
      summary: summary,
      embeddings: embeddings,
      tags: List<String>.unmodifiable(tags),
    );
  }
}
