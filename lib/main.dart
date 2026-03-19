// ============================================================
// [App Entry Point] main.dart
//
// Bootstraps la aplicación NoteAI con:
//   1. WidgetsFlutterBinding — requerido antes de cualquier async
//   2. flutter_dotenv — carga las API keys desde .env al inicio
//   3. IsarDataSourceImpl.getInstance() — abre la DB antes del primer frame
//   4. ProviderScope — contenedor raíz para todos los providers Riverpod
//   5. DynamicColorBuilder — aplica theming Material You (Monet)
//   6. GoRouter — navegación declarativa con soporte de deep-links
//
// Decisiones arquitectónicas:
//   - Isar se inicializa ANTES de runApp() para garantizar que la DB
//     está lista cuando el primer provider intente leerla. Hacerlo dentro
//     de un FutureProvider introduciría una pantalla de carga innecesaria
//     en cada cold start.
//   - ProviderScope envuelve el árbol completo de widgets para que TODOS
//     los descendientes puedan acceder a providers via ref.watch/read.
//   - GoRouter se define como final local (no como provider) porque la
//     configuración de rutas es estática — nunca cambia en runtime.
// ============================================================

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noteai/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import 'data/datasources/local/isar_datasource.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/folders_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/editor_screen.dart';
import 'presentation/screens/insights_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/theme/app_colors.dart';

Future<void> main() async {
  // Requerido antes de cualquier operación async o uso de plugins.
  // Inicializa el binding entre Flutter engine y el framework Dart.
  WidgetsFlutterBinding.ensureInitialized();

  // Carga variables de entorno desde el archivo .env.
  // El archivo .env está listado en pubspec.yaml como asset para que Flutter
  // lo empaquete con la app. Está excluido de git vía .gitignore.
  //
  // En CI/CD de producción: inyectar secrets via variables de entorno
  // en tiempo de build, no comprometiendo el .env file.
  await dotenv.load();

  // Inicializa la instancia singleton de Isar antes de lanzar la app.
  //
  // Por qué aquí y no dentro de un FutureProvider?
  // Si Isar se inicializara de forma lazy dentro de un provider, el primer
  // frame de la app mostraría un estado de carga en TODAS las pantallas que
  // usen datos locales. Inicializarlo aquí garantiza que la DB está lista
  // en el primer build(), resultando en una experiencia de inicio más fluida.
  //
  // El patrón Singleton de IsarDataSourceImpl garantiza que las llamadas
  // subsecuentes a getInstance() retornen la misma instancia ya inicializada.
  await IsarDataSourceImpl.getInstance();

  runApp(
    // ProviderScope es la raíz del grafo de dependencias de Riverpod.
    // Todos los providers declarados con @riverpod se resuelven de forma
    // lazy dentro de este scope. Nunca anidar ProviderScopes a menos que
    // se quiera sobreescribir providers intencionalmente para tests o feature flags.
    const ProviderScope(
      child: NoteAIApp(),
    ),
  );
}

/// Widget raíz de la aplicación.
///
/// Usa [DynamicColorBuilder] para aplicar theming Monet en Android 12+.
/// En iOS y Android antiguo, usa la paleta derivada de [kSeedColor].
/// Observa [settingsProvider.defaultLanguage] para aplicar el locale activo.
class NoteAIApp extends ConsumerWidget {
  const NoteAIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the user's preferred ThemeMode from persisted settings.
    // This triggers a MaterialApp rebuild whenever the user changes the
    // theme in Settings, making the change instant without a restart.
    //
    // ref.watch is safe here: NoteAIApp sits at the root of the widget tree
    // and is designed to rebuild when theme changes.
    final themeMode = ref.watch(
      settingsProvider.select((s) => s.themeMode),
    );

    // Map the persisted language string to a Flutter Locale.
    // 'Spanish' → Locale('es'), everything else (including 'English') → Locale('en').
    final language = ref.watch(settingsProvider.select((s) => s.defaultLanguage));
    final locale = language == 'Spanish' ? const Locale('es') : const Locale('en');

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        // Preferir esquemas dinámicos (Monet) cuando están disponibles.
        // Hacer fallback a esquemas derivados del seed color en plataformas sin soporte.
        final lightScheme =
            lightDynamic ?? buildFallbackColorScheme(Brightness.light);
        final darkScheme =
            darkDynamic ?? buildFallbackColorScheme(Brightness.dark);

        return MaterialApp.router(
          title: 'Notea AI',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(
            colorScheme: lightScheme,
            brightness: Brightness.light,
          ),
          darkTheme: buildAppTheme(
            colorScheme: darkScheme,
            brightness: Brightness.dark,
          ),
          // ThemeMode is now driven by [settingsProvider] instead of a
          // hardcoded ThemeMode.system. The user can override this in Settings.
          themeMode: themeMode,
          // Locale driven by the language setting persisted in [settingsProvider].
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _router,
        );
      },
    );
  }
}

/// Configuración del router de la aplicación.
///
/// GoRouter se usa sobre Navigator 2.0 directamente porque provee:
///   - Definiciones de rutas declarativas (legibles, testeables)
///   - Manejo automático de deep-links (requerido para Android app links)
///   - Parsing de parámetros de path con seguridad de tipos
///
/// Las rutas se definen aquí (no en un provider) porque son configuración
/// estática que no depende del estado en runtime.
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/editor/:id',
      name: 'editor',
      builder: (context, state) => EditorScreen(
        // 'new' es el valor centinela para crear una nota nueva.
        // int.tryParse retorna null para 'new', que EditorScreen maneja.
        noteId: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/folders',
      name: 'folders',
      builder: (context, state) => const FoldersScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      // Settings uses the same vertical slide + fade transition as Insights
      // to distinguish it from the lateral home→editor push pattern.
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const SettingsScreen(),
        transitionDuration: const Duration(milliseconds: 320),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slideAnimation = Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: CurveTween(curve: Curves.easeIn).animate(animation),
            child: SlideTransition(position: slideAnimation, child: child),
          );
        },
      ),
    ),
    GoRoute(
      path: '/insights',
      name: 'insights',
      // Custom transition: vertical shared-axis feel using a fade + slide.
      // This distinguishes the insights drill-down from the standard
      // horizontal push transition used between peer screens.
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const InsightsScreen(),
        transitionDuration: const Duration(milliseconds: 350),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Vertical slide + fade: conveys "zooming into a detail view".
          final slideAnimation = Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: CurveTween(curve: Curves.easeIn).animate(animation),
            child: SlideTransition(position: slideAnimation, child: child),
          );
        },
      ),
    ),
  ],
);
