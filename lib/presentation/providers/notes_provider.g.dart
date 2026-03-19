// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$isarDataSourceHash() => r'd04cb4c899c13b647aa59b5da55221875c829b9c';

/// Provee la instancia singleton de [IsarDataSource].
///
/// keepAlive: true porque la conexión a Isar debe vivir durante todo
/// el ciclo de vida de la app. Auto-dispose cerraría la DB al salir
/// de una pantalla, forzando re-inicializaciones costosas.
///
/// Por qué FutureProvider y no Provider?
/// IsarDataSourceImpl.getInstance() es asíncrono (requiere I/O de disco).
/// FutureProvider maneja el estado async (loading/data/error) automáticamente.
///
/// Copied from [isarDataSource].
@ProviderFor(isarDataSource)
final isarDataSourceProvider = FutureProvider<IsarDataSource>.internal(
  isarDataSource,
  name: r'isarDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$isarDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef IsarDataSourceRef = FutureProviderRef<IsarDataSource>;
String _$noteRepositoryHash() => r'65a296cb9836ef667ef9690080d5481f7c4fc992';

/// Provee la implementación de [NoteRepository] como singleton.
///
/// Depende de [isarDataSourceProvider] — Riverpod resuelve la dependencia
/// automáticamente y re-evalúa este provider si el datasource cambia.
///
/// Copied from [noteRepository].
@ProviderFor(noteRepository)
final noteRepositoryProvider = FutureProvider<NoteRepository>.internal(
  noteRepository,
  name: r'noteRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$noteRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef NoteRepositoryRef = FutureProviderRef<NoteRepository>;
String _$usageRepositoryHash() => r'662090a2dc18176806db8ce523713d784d44c50a';

/// Provee la implementación de [UsageRepository] (Budget Guardian) como singleton.
///
/// Copied from [usageRepository].
@ProviderFor(usageRepository)
final usageRepositoryProvider = FutureProvider<UsageRepository>.internal(
  usageRepository,
  name: r'usageRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$usageRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef UsageRepositoryRef = FutureProviderRef<UsageRepository>;
String _$budgetStatusHash() => r'302f124f1a055129155270d789df13925e0f0d0d';

/// Verifica si el uso de IA en la nube está permitido dado el gasto del mes.
///
/// Retorna [BudgetStatus.blocked] cuando se alcanza el límite de $10/mes.
/// Este provider es observado por la UI del editor y por AiRepositoryImpl
/// antes de despachar cualquier llamada a Gemini.
///
/// Copied from [budgetStatus].
@ProviderFor(budgetStatus)
final budgetStatusProvider = AutoDisposeFutureProvider<BudgetStatus>.internal(
  budgetStatus,
  name: r'budgetStatusProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$budgetStatusHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef BudgetStatusRef = AutoDisposeFutureProviderRef<BudgetStatus>;
String _$currentMonthSpendHash() => r'4d1f26f015678ee6398f6b714f9068fb396c98bb';

/// Gasto total en USD del mes actual para mostrar en la UI de insights.
///
/// Copied from [currentMonthSpend].
@ProviderFor(currentMonthSpend)
final currentMonthSpendProvider = AutoDisposeFutureProvider<double>.internal(
  currentMonthSpend,
  name: r'currentMonthSpendProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currentMonthSpendHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CurrentMonthSpendRef = AutoDisposeFutureProviderRef<double>;
String _$notesNotifierHash() => r'2184c2f269bc44c1c7da8b9318b42254840806ea';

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
///
/// Copied from [NotesNotifier].
@ProviderFor(NotesNotifier)
final notesNotifierProvider =
    AutoDisposeAsyncNotifierProvider<NotesNotifier, List<Note>>.internal(
  NotesNotifier.new,
  name: r'notesNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$notesNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$NotesNotifier = AutoDisposeAsyncNotifier<List<Note>>;
String _$selectedCategoryHash() => r'873cc9786873565f02210a29edbbf92297e6c5a4';

/// Categoría seleccionada actualmente para filtrar notas en la home screen.
///
/// @riverpod sin keepAlive usa auto-dispose — este provider se destruye
/// cuando no hay widgets observándolo, lo que es el comportamiento
/// correcto para estado de UI efímero como un filtro de pantalla.
///
/// Copied from [SelectedCategory].
@ProviderFor(SelectedCategory)
final selectedCategoryProvider =
    AutoDisposeNotifierProvider<SelectedCategory, String>.internal(
  SelectedCategory.new,
  name: r'selectedCategoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$selectedCategoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SelectedCategory = AutoDisposeNotifier<String>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
