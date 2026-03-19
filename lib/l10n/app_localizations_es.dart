// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Notea AI';

  @override
  String get cancel => 'Cancelar';

  @override
  String get retry => 'Reintentar';

  @override
  String get categoryAll => 'Todas';

  @override
  String get categoryWork => 'Trabajo';

  @override
  String get categoryIdeas => 'Ideas';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryCreative => 'Creativo';

  @override
  String get backToExit => 'Presiona atrás para salir';

  @override
  String get searchTooltip => 'Buscar notas';

  @override
  String get noNotesYet => 'Sin notas aún';

  @override
  String noCategoryNotes(String category) {
    return 'Sin notas de $category';
  }

  @override
  String get tapToCreate => 'Toca AI Magic para crear tu primera nota';

  @override
  String get couldNotLoadNotes => 'No se pudieron cargar las notas';

  @override
  String get navHome => 'INICIO';

  @override
  String get navInsights => 'INSIGHTS';

  @override
  String get navFolders => 'CARPETAS';

  @override
  String get navSettings => 'AJUSTES';

  @override
  String get editNote => 'Editar Nota';

  @override
  String get newNote => 'Nueva Nota';

  @override
  String get titleHint => 'Título';

  @override
  String get contentHint => 'Empieza a escribir...';

  @override
  String get saveTooltip => 'Guardar nota';

  @override
  String get aiActionsTooltip => 'Acciones IA';

  @override
  String get revertTooltip => 'Revertir al original';

  @override
  String get categoryTooltip => 'Categoría';

  @override
  String get nothingToPreview => 'Nada que previsualizar aún.';

  @override
  String get titleRequired => 'Por favor añade un título antes de guardar';

  @override
  String saveFailed(String error) {
    return 'Error al guardar: $error';
  }

  @override
  String get undoLabel => 'Deshacer';

  @override
  String get copyLabel => 'Copiar';

  @override
  String get writeSomethingFirst => 'Escribe algo primero.';

  @override
  String summarizeFailed(String message) {
    return 'Error al resumir: $message';
  }

  @override
  String get toneUpdated => 'Tono actualizado a profesional.';

  @override
  String toneFailed(String message) {
    return 'Error al cambiar el tono: $message';
  }

  @override
  String get ideaExpanded =>
      'Idea expandida. Toca el botón de vista previa para editar.';

  @override
  String expandFailed(String message) {
    return 'Error al expandir: $message';
  }

  @override
  String get grammarFixed => 'Gramática corregida.';

  @override
  String grammarFailed(String message) {
    return 'Error al corregir: $message';
  }

  @override
  String translateSuccess(String language) {
    return 'Traducido a $language.';
  }

  @override
  String translateFailed(String message) {
    return 'Error al traducir: $message';
  }

  @override
  String get formatSuccess => 'Texto formateado.';

  @override
  String formatFailed(String message) {
    return 'Error al formatear: $message';
  }

  @override
  String get tasksLabel => 'Tareas:';

  @override
  String tasksFailed(String message) {
    return 'Error al extraer tareas: $message';
  }

  @override
  String get aiAssistant => 'ASISTENTE IA';

  @override
  String get poweredByGemini => 'Desarrollado con Gemini';

  @override
  String get summarize => 'Resumir';

  @override
  String get extractTasks => 'Extraer Tareas';

  @override
  String get changeTone => 'Cambiar Tono';

  @override
  String get expandIdea => 'Expandir Idea';

  @override
  String get fixGrammar => 'Corregir Gramática';

  @override
  String get translate => 'Traducir';

  @override
  String get formatText => 'Formatear Texto';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get sectionAppearance => 'Apariencia';

  @override
  String get appTheme => 'Tema de la aplicación';

  @override
  String get themeFollowsDevice => 'Sigue la configuración del dispositivo';

  @override
  String get themeAlwaysLight => 'Siempre claro';

  @override
  String get themeAlwaysDark => 'Siempre oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get sectionAI => 'IA';

  @override
  String get monthlyBudget => 'Presupuesto mensual';

  @override
  String get translateLanguage => 'Idioma de traducción';

  @override
  String get notesForInsights => 'Notas para Insights';

  @override
  String notesCount(int count) {
    return '$count notas';
  }

  @override
  String get sectionNotes => 'Notas';

  @override
  String get defaultCategory => 'Categoría por defecto';

  @override
  String get confirmBeforeDelete => 'Confirmar antes de borrar';

  @override
  String get confirmDeleteOn => 'Muestra un diálogo de confirmación';

  @override
  String get confirmDeleteOff => 'Borrado directo sin confirmación';

  @override
  String get sectionData => 'Datos';

  @override
  String get clearInsightsHistory => 'Borrar historial de Insights';

  @override
  String get clearInsightsDesc => 'Elimina todos los análisis guardados';

  @override
  String get exportNotes => 'Exportar notas';

  @override
  String get exportNotesDesc => 'Descarga todas tus notas como texto plano';

  @override
  String get sectionAbout => 'Acerca de';

  @override
  String appVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get githubRepo => 'Repositorio GitHub';

  @override
  String get viewSourceCode => 'Ver código fuente';

  @override
  String get technologies => 'Tecnologías';

  @override
  String get clearInsightsDialogTitle => 'Borrar historial';

  @override
  String get clearInsightsDialogContent =>
      'Todos los análisis guardados se eliminarán permanentemente. Esta acción no se puede deshacer.';

  @override
  String get clearLabel => 'Borrar';

  @override
  String get noNotesToExport => 'No hay notas para exportar aún.';

  @override
  String get historyClearedMsg => 'Historial de insights eliminado.';

  @override
  String get couldNotOpenBrowser => 'No se pudo abrir el navegador.';

  @override
  String exportFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String couldNotClearHistory(String error) {
    return 'No se pudo borrar el historial: $error';
  }

  @override
  String get insightsHistoryTitle => 'Historial de Insights';

  @override
  String get couldNotLoadHistory => 'No se pudo cargar el historial';

  @override
  String get noAnalysesYet => 'Sin análisis aún';

  @override
  String get noAnalysesDesc =>
      'Ve a Insights y toca \"Analizar\" para\ngenerar tu primer análisis de IA.';

  @override
  String get goToInsights => 'Ir a Insights';

  @override
  String analysisNumber(int number) {
    return 'Análisis #$number';
  }

  @override
  String get moodLabel => 'Estado';

  @override
  String get productivityLabel => 'Productividad';

  @override
  String get insightsLabel => 'Insights';

  @override
  String get yourInsights => 'Tus Insights';

  @override
  String get analyze => 'Analizar';

  @override
  String get shareInsightsTooltip => 'Compartir insights';

  @override
  String get topicDistribution => 'Distribución de Temas';

  @override
  String get aiHighlights => 'Destacados IA';

  @override
  String get weeklySummary => 'Resumen Semanal';

  @override
  String get goalTracking => 'Seguimiento de Metas';

  @override
  String get recommendations => 'Recomendaciones';

  @override
  String get poweredByGeminiPro => 'Desarrollado con Gemini Pro';

  @override
  String get creatingInsights => 'Creando tus insights...';

  @override
  String get analyzingNotes => 'Analizando tus notas con IA';

  @override
  String get couldNotGenerateInsights => 'No se pudieron generar los insights';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get newInsightsLabel => 'Nuevos Insights';

  @override
  String budgetPerMonth(String amount) {
    return '\$$amount/mes';
  }

  @override
  String aiBudgetLabel(String spend) {
    return 'Presupuesto IA: \$$spend / \$10.00';
  }

  @override
  String get searchHint => 'Buscar notas';

  @override
  String get searchType => 'Escribe para buscar tus notas';

  @override
  String searchNoResults(String query) {
    return 'Sin resultados para \"$query\"';
  }

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileColorLabel => 'Color';

  @override
  String get profileInitialLabel => 'Letra o emoji';

  @override
  String get profileInitialHint => 'ej. A, 😊';
}
