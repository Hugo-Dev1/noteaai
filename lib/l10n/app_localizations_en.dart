// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Notea AI';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryWork => 'Work';

  @override
  String get categoryIdeas => 'Ideas';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryCreative => 'Creative';

  @override
  String get backToExit => 'Press back again to exit';

  @override
  String get searchTooltip => 'Search notes';

  @override
  String get noNotesYet => 'No notes yet';

  @override
  String noCategoryNotes(String category) {
    return 'No $category notes';
  }

  @override
  String get tapToCreate => 'Tap AI Magic to create your first note';

  @override
  String get couldNotLoadNotes => 'Could not load notes';

  @override
  String get navHome => 'HOME';

  @override
  String get navInsights => 'INSIGHTS';

  @override
  String get navFolders => 'FOLDERS';

  @override
  String get navSettings => 'SETTINGS';

  @override
  String get editNote => 'Edit Note';

  @override
  String get newNote => 'New Note';

  @override
  String get titleHint => 'Title';

  @override
  String get contentHint => 'Start writing...';

  @override
  String get saveTooltip => 'Save note';

  @override
  String get aiActionsTooltip => 'AI Actions';

  @override
  String get revertTooltip => 'Revert to original';

  @override
  String get categoryTooltip => 'Category';

  @override
  String get nothingToPreview => 'Nothing to preview yet.';

  @override
  String get titleRequired => 'Please add a title before saving';

  @override
  String saveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get undoLabel => 'Undo';

  @override
  String get copyLabel => 'Copy';

  @override
  String get writeSomethingFirst => 'Write something first.';

  @override
  String summarizeFailed(String message) {
    return 'Summarize failed: $message';
  }

  @override
  String get toneUpdated => 'Tone updated to professional.';

  @override
  String toneFailed(String message) {
    return 'Tone change failed: $message';
  }

  @override
  String get ideaExpanded => 'Idea expanded. Tap the preview button to edit.';

  @override
  String expandFailed(String message) {
    return 'Expand failed: $message';
  }

  @override
  String get grammarFixed => 'Grammar fixed.';

  @override
  String grammarFailed(String message) {
    return 'Fix grammar failed: $message';
  }

  @override
  String translateSuccess(String language) {
    return 'Translated to $language.';
  }

  @override
  String translateFailed(String message) {
    return 'Translation failed: $message';
  }

  @override
  String get formatSuccess => 'Text formatted.';

  @override
  String formatFailed(String message) {
    return 'Format failed: $message';
  }

  @override
  String get tasksLabel => 'Tasks:';

  @override
  String tasksFailed(String message) {
    return 'Task extraction failed: $message';
  }

  @override
  String get aiAssistant => 'AI ASSISTANT';

  @override
  String get poweredByGemini => 'Powered by Gemini';

  @override
  String get summarize => 'Summarize';

  @override
  String get extractTasks => 'Extract Tasks';

  @override
  String get changeTone => 'Change Tone';

  @override
  String get expandIdea => 'Expand Idea';

  @override
  String get fixGrammar => 'Fix Grammar';

  @override
  String get translate => 'Translate';

  @override
  String get formatText => 'Format Text';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get appTheme => 'App Theme';

  @override
  String get themeFollowsDevice => 'Follows device setting';

  @override
  String get themeAlwaysLight => 'Always light';

  @override
  String get themeAlwaysDark => 'Always dark';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get sectionAI => 'AI';

  @override
  String get monthlyBudget => 'Monthly Budget';

  @override
  String get translateLanguage => 'Translation Language';

  @override
  String get notesForInsights => 'Notes for Insights';

  @override
  String notesCount(int count) {
    return '$count notes';
  }

  @override
  String get sectionNotes => 'Notes';

  @override
  String get defaultCategory => 'Default Category';

  @override
  String get confirmBeforeDelete => 'Confirm before deleting';

  @override
  String get confirmDeleteOn => 'Shows a confirmation dialog';

  @override
  String get confirmDeleteOff => 'Direct delete without confirmation';

  @override
  String get sectionData => 'Data';

  @override
  String get clearInsightsHistory => 'Clear Insights History';

  @override
  String get clearInsightsDesc => 'Deletes all saved analyses';

  @override
  String get exportNotes => 'Export Notes';

  @override
  String get exportNotesDesc => 'Download all your notes as plain text';

  @override
  String get sectionAbout => 'About';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get githubRepo => 'GitHub Repository';

  @override
  String get viewSourceCode => 'View source code';

  @override
  String get technologies => 'Technologies';

  @override
  String get clearInsightsDialogTitle => 'Clear Insights History';

  @override
  String get clearInsightsDialogContent =>
      'All saved AI analysis snapshots will be permanently deleted. This cannot be undone.';

  @override
  String get clearLabel => 'Clear';

  @override
  String get noNotesToExport => 'No notes to export yet.';

  @override
  String get historyClearedMsg => 'Insights history cleared.';

  @override
  String get couldNotOpenBrowser => 'Could not open browser.';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String couldNotClearHistory(String error) {
    return 'Could not clear history: $error';
  }

  @override
  String get insightsHistoryTitle => 'Insights History';

  @override
  String get couldNotLoadHistory => 'Could not load history';

  @override
  String get noAnalysesYet => 'No analyses yet';

  @override
  String get noAnalysesDesc =>
      'Go to Insights and tap \"Analyze\" to\ngenerate your first AI analysis.';

  @override
  String get goToInsights => 'Go to Insights';

  @override
  String analysisNumber(int number) {
    return 'Analysis #$number';
  }

  @override
  String get moodLabel => 'Mood';

  @override
  String get productivityLabel => 'Productivity';

  @override
  String get insightsLabel => 'Insights';

  @override
  String get yourInsights => 'Your Insights';

  @override
  String get analyze => 'Analyze';

  @override
  String get shareInsightsTooltip => 'Share insights';

  @override
  String get topicDistribution => 'Topic Distribution';

  @override
  String get aiHighlights => 'AI Highlights';

  @override
  String get weeklySummary => 'Weekly Summary';

  @override
  String get goalTracking => 'Goal Tracking';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get poweredByGeminiPro => 'Powered by Gemini Pro';

  @override
  String get creatingInsights => 'Creating your insights...';

  @override
  String get analyzingNotes => 'Analyzing your notes with AI';

  @override
  String get couldNotGenerateInsights => 'Could not generate insights';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get newInsightsLabel => 'New Insights';

  @override
  String budgetPerMonth(String amount) {
    return '\$$amount/mo';
  }

  @override
  String aiBudgetLabel(String spend) {
    return 'AI Budget: \$$spend / \$10.00';
  }

  @override
  String get searchHint => 'Search notes';

  @override
  String get searchType => 'Type to search your notes';

  @override
  String searchNoResults(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileColorLabel => 'Color';

  @override
  String get profileInitialLabel => 'Letter or emoji';

  @override
  String get profileInitialHint => 'e.g. A, 😊';
}
