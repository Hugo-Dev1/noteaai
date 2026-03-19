// ============================================================
// [Data Layer] IsarDataSource — Implementación Local de Base de Datos
//
// Provee operaciones CRUD tipadas sobre Isar para [NoteModel] y
// [AiUsageModel]. Una única instancia Isar sirve ambas colecciones
// porque Isar recomienda una instancia por app (no una por colección).
//
// Por qué Isar sobre Hive o SQLite?
//   - API de queries type-safe (sin strings SQL crudos)
//   - Soporte async completo sin bloquear el thread de UI
//   - Writes 10–100x más rápidos que Hive en datasets grandes
//   - Soporte multi-isolate nativo para procesamiento en background
//
// Patrón Singleton: IsarDataSourceImpl._() + static getInstance()
// garantiza que la DB se abre exactamente una vez por ciclo de vida de la app.
// path_provider determina el directorio correcto por plataforma.
//
// Después de modificar modelos @collection, ejecutar:
//   dart run build_runner build --delete-conflicting-outputs
// ============================================================

import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/ai_usage_model.dart';
import '../../models/note_model.dart';

/// LOCAL DATA SOURCE — Isar Database
///
/// Interfaz abstracta para que [IsarDataSourceImpl] pueda ser mockeado en tests
/// sin tocar la instancia real de Isar.
abstract interface class IsarDataSource {
  // ── Note Operations ─────────────────────────────────────────

  /// Retorna todos los [NoteModel] ordenados por [updatedAt] descendente.
  Future<List<NoteModel>> getAllNotes();

  /// Retorna un único [NoteModel] por [id], o null si no existe.
  Future<NoteModel?> getNoteById(int id);

  /// Inserta o actualiza un [NoteModel]. Retorna el modelo con el ID asignado.
  ///
  /// Isar.put() realiza un upsert: si id == Isar.autoIncrement se inserta
  /// como nuevo registro; si id ya existe, se actualiza.
  Future<NoteModel> saveNote(NoteModel model);

  /// Elimina permanentemente la nota con el [id] dado.
  Future<void> deleteNote(int id);

  /// Retorna todas las notas que pertenecen a la [category] dada.
  Future<List<NoteModel>> getNotesByCategory(String category);

  // ── AI Usage Operations ─────────────────────────────────────

  /// Retorna el [AiUsageModel] para [month]/[year], o null si no existe.
  Future<AiUsageModel?> getUsageByMonth(int month, int year);

  /// Inserta o actualiza un [AiUsageModel]. Retorna el modelo guardado.
  Future<AiUsageModel> saveUsage(AiUsageModel model);

  /// Retorna los últimos [count] registros de uso mensual, ordenados
  /// por año y mes descendente.
  Future<List<AiUsageModel>> getUsageHistory(int count);
}

/// Implementación Isar de [IsarDataSource].
///
/// Abre la base de datos de forma lazy en el primer acceso mediante
/// el constructor de fábrica asíncrono [getInstance]. Todas las
/// operaciones de escritura usan transacciones explícitas (writeTxn)
/// que Isar requiere para garantizar consistencia ACID.
class IsarDataSourceImpl implements IsarDataSource {
  // Constructor privado — usa [getInstance] para obtener la instancia.
  IsarDataSourceImpl._();

  static IsarDataSourceImpl? _instance;
  static Isar? _isar;

  /// Punto de acceso singleton asíncrono.
  ///
  /// Por qué static + async factory en lugar de un provider síncrono?
  /// Isar.open() es asíncrono (necesita path_provider y E/S de disco).
  /// El patrón singleton static garantiza que la DB se abre exactamente
  /// una vez aunque múltiples providers llamen getInstance() simultáneamente.
  static Future<IsarDataSourceImpl> getInstance() async {
    _instance ??= IsarDataSourceImpl._();
    await _instance!._openDatabase();
    return _instance!;
  }

  /// Abre la instancia Isar si todavía no está abierta.
  ///
  /// Isar.isOpen previene que se intente abrir la DB dos veces.
  /// El parámetro [name] identifica la DB — crítico en tests donde
  /// se pueden abrir múltiples instancias con nombres distintos.
  Future<void> _openDatabase() async {
    if (_isar != null && _isar!.isOpen) return;

    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      // Todos los schemas deben estar registrados en esta lista.
      // Olvidar un schema aquí genera StateError en runtime.
      [NoteModelSchema, AiUsageModelSchema],
      directory: dir.path,
      name: 'noteai_db',
    );
  }

  /// Accessor interno que lanza [StateError] si la DB no está abierta.
  ///
  /// En lugar de usar _isar! directamente (que daría null-deref poco claro),
  /// este getter provee un mensaje de error accionable para debugging.
  Isar get _db {
    if (_isar == null || !_isar!.isOpen) {
      throw StateError(
        'La base de datos Isar no está abierta. '
        'Asegúrate de llamar IsarDataSourceImpl.getInstance() antes de usar la DB.',
      );
    }
    return _isar!;
  }

  // ── Notes Implementation ─────────────────────────────────────

  @override
  Future<List<NoteModel>> getAllNotes() {
    // sortByUpdatedAtDesc() usa el índice @Index(type: IndexType.value) en
    // updatedAt — O(log n) en lugar del O(n log n) de un sort en memoria.
    return _db.noteModels.where().sortByUpdatedAtDesc().findAll();
  }

  @override
  Future<List<NoteModel>> getNotesByCategory(String category) {
    if (category == 'All') return getAllNotes();

    // filter().categoryEqualTo() aprovecha el @Index() en category
    // para un lookup O(log n) en el árbol B de Isar.
    return _db.noteModels
        .filter()
        .categoryEqualTo(category)
        .sortByUpdatedAtDesc()
        .findAll();
  }

  @override
  Future<NoteModel?> getNoteById(int id) {
    return _db.noteModels.get(id);
  }

  @override
  Future<NoteModel> saveNote(NoteModel model) async {
    // writeTxn() inicia una transacción de escritura explícita.
    // Isar requiere que todas las escrituras ocurran dentro de una transacción.
    // put() realiza upsert: inserta si id == autoIncrement, actualiza si existe.
    final assignedId = await _db.writeTxn(() => _db.noteModels.put(model));

    // Actualizamos el id en el modelo para que el caller reciba el ID asignado.
    // Esto es importante para notas nuevas donde id era Isar.autoIncrement.
    model.id = assignedId;
    return model;
  }

  @override
  Future<void> deleteNote(int id) {
    return _db.writeTxn(() => _db.noteModels.delete(id));
  }

  // ── AI Usage Implementation ───────────────────────────────────

  @override
  Future<AiUsageModel?> getUsageByMonth(int month, int year) {
    // El @CompositeIndex(month, year) hace este query O(log n).
    // filter() encadena condiciones — Isar las evalúa en el índice compuesto.
    return _db.aiUsageModels
        .filter()
        .monthEqualTo(month)
        .and()
        .yearEqualTo(year)
        .findFirst();
  }

  @override
  Future<AiUsageModel> saveUsage(AiUsageModel model) async {
    final assignedId =
        await _db.writeTxn(() => _db.aiUsageModels.put(model));
    model.id = assignedId;
    return model;
  }

  @override
  Future<List<AiUsageModel>> getUsageHistory(int count) {
    // sortByYearDesc().thenByMonthDesc() ordena cronológicamente descendente.
    // limit(count) evita traer toda la tabla cuando solo necesitamos los últimos N meses.
    return _db.aiUsageModels
        .where()
        .sortByYearDesc()
        .thenByMonthDesc()
        .limit(count)
        .findAll();
  }
}
