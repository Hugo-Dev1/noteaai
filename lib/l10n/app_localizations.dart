import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Notea AI'**
  String get appTitle;

  /// Generic cancel label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Generic retry label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Filter chip label for all categories
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// Work category label
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// Ideas category label
  ///
  /// In en, this message translates to:
  /// **'Ideas'**
  String get categoryIdeas;

  /// Personal category label
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// Creative category label
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get categoryCreative;

  /// Snackbar shown when user presses back once on home
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get backToExit;

  /// Search icon button tooltip on HomeScreen
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get searchTooltip;

  /// Empty state title when there are no notes at all
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noNotesYet;

  /// Empty state title for a specific category
  ///
  /// In en, this message translates to:
  /// **'No {category} notes'**
  String noCategoryNotes(String category);

  /// Empty state subtitle on HomeScreen
  ///
  /// In en, this message translates to:
  /// **'Tap AI Magic to create your first note'**
  String get tapToCreate;

  /// Error state title on HomeScreen
  ///
  /// In en, this message translates to:
  /// **'Could not load notes'**
  String get couldNotLoadNotes;

  /// Bottom nav label for home tab
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get navHome;

  /// Bottom nav label for insights tab
  ///
  /// In en, this message translates to:
  /// **'INSIGHTS'**
  String get navInsights;

  /// Bottom nav label for folders tab
  ///
  /// In en, this message translates to:
  /// **'FOLDERS'**
  String get navFolders;

  /// Bottom nav label for settings tab
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get navSettings;

  /// AppBar title when editing an existing note
  ///
  /// In en, this message translates to:
  /// **'Edit Note'**
  String get editNote;

  /// AppBar title when creating a new note
  ///
  /// In en, this message translates to:
  /// **'New Note'**
  String get newNote;

  /// Hint text for the note title field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleHint;

  /// Hint text for the note content field
  ///
  /// In en, this message translates to:
  /// **'Start writing...'**
  String get contentHint;

  /// Tooltip on the save icon button in EditorScreen
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveTooltip;

  /// Tooltip on the AI sparkle button in EditorScreen
  ///
  /// In en, this message translates to:
  /// **'AI Actions'**
  String get aiActionsTooltip;

  /// Tooltip on the undo AI replacement button
  ///
  /// In en, this message translates to:
  /// **'Revert to original'**
  String get revertTooltip;

  /// Tooltip on the category popup menu button
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryTooltip;

  /// Shown in preview mode when content is empty
  ///
  /// In en, this message translates to:
  /// **'Nothing to preview yet.'**
  String get nothingToPreview;

  /// Snackbar when user tries to save with no title
  ///
  /// In en, this message translates to:
  /// **'Please add a title before saving'**
  String get titleRequired;

  /// Snackbar when saving a note throws an exception
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String saveFailed(String error);

  /// SnackBarAction label to undo an AI replacement
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoLabel;

  /// SnackBarAction label to copy summarized text
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLabel;

  /// Snackbar when an AI action is triggered on empty content
  ///
  /// In en, this message translates to:
  /// **'Write something first.'**
  String get writeSomethingFirst;

  /// Snackbar when summarization fails
  ///
  /// In en, this message translates to:
  /// **'Summarize failed: {message}'**
  String summarizeFailed(String message);

  /// Snackbar after a successful tone change
  ///
  /// In en, this message translates to:
  /// **'Tone updated to professional.'**
  String get toneUpdated;

  /// Snackbar when tone change fails
  ///
  /// In en, this message translates to:
  /// **'Tone change failed: {message}'**
  String toneFailed(String message);

  /// Snackbar after successful idea expansion
  ///
  /// In en, this message translates to:
  /// **'Idea expanded. Tap the preview button to edit.'**
  String get ideaExpanded;

  /// Snackbar when idea expansion fails
  ///
  /// In en, this message translates to:
  /// **'Expand failed: {message}'**
  String expandFailed(String message);

  /// Snackbar after successful grammar fix
  ///
  /// In en, this message translates to:
  /// **'Grammar fixed.'**
  String get grammarFixed;

  /// Snackbar when grammar fix fails
  ///
  /// In en, this message translates to:
  /// **'Fix grammar failed: {message}'**
  String grammarFailed(String message);

  /// Snackbar after a successful translation
  ///
  /// In en, this message translates to:
  /// **'Translated to {language}.'**
  String translateSuccess(String language);

  /// Snackbar when translation fails
  ///
  /// In en, this message translates to:
  /// **'Translation failed: {message}'**
  String translateFailed(String message);

  /// Snackbar after successful text formatting
  ///
  /// In en, this message translates to:
  /// **'Text formatted.'**
  String get formatSuccess;

  /// Snackbar when text formatting fails
  ///
  /// In en, this message translates to:
  /// **'Format failed: {message}'**
  String formatFailed(String message);

  /// Prefix label shown before extracted tasks in snackbar
  ///
  /// In en, this message translates to:
  /// **'Tasks:'**
  String get tasksLabel;

  /// Snackbar when task extraction fails
  ///
  /// In en, this message translates to:
  /// **'Task extraction failed: {message}'**
  String tasksFailed(String message);

  /// Header label inside the AI overlay menu
  ///
  /// In en, this message translates to:
  /// **'AI ASSISTANT'**
  String get aiAssistant;

  /// Footer attribution inside the AI overlay menu
  ///
  /// In en, this message translates to:
  /// **'Powered by Gemini'**
  String get poweredByGemini;

  /// AI action: summarize note
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get summarize;

  /// AI action: extract tasks from note
  ///
  /// In en, this message translates to:
  /// **'Extract Tasks'**
  String get extractTasks;

  /// AI action: change note tone
  ///
  /// In en, this message translates to:
  /// **'Change Tone'**
  String get changeTone;

  /// AI action: expand note idea
  ///
  /// In en, this message translates to:
  /// **'Expand Idea'**
  String get expandIdea;

  /// AI action: fix grammar in note
  ///
  /// In en, this message translates to:
  /// **'Fix Grammar'**
  String get fixGrammar;

  /// AI action: translate note
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// AI action: format note text
  ///
  /// In en, this message translates to:
  /// **'Format Text'**
  String get formatText;

  /// AppBar title on SettingsScreen
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Section header for appearance settings
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// Label for the theme selector row
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appTheme;

  /// Subtitle when ThemeMode.system is selected
  ///
  /// In en, this message translates to:
  /// **'Follows device setting'**
  String get themeFollowsDevice;

  /// Subtitle when ThemeMode.light is selected
  ///
  /// In en, this message translates to:
  /// **'Always light'**
  String get themeAlwaysLight;

  /// Subtitle when ThemeMode.dark is selected
  ///
  /// In en, this message translates to:
  /// **'Always dark'**
  String get themeAlwaysDark;

  /// Segmented button label for system theme
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Segmented button label for light theme
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Segmented button label for dark theme
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Section header for AI settings
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get sectionAI;

  /// Label for the budget slider in settings
  ///
  /// In en, this message translates to:
  /// **'Monthly Budget'**
  String get monthlyBudget;

  /// Label for the translation language dropdown
  ///
  /// In en, this message translates to:
  /// **'Translation Language'**
  String get translateLanguage;

  /// Label for the notes-to-analyze slider
  ///
  /// In en, this message translates to:
  /// **'Notes for Insights'**
  String get notesForInsights;

  /// Display value badge for notes-to-analyze slider
  ///
  /// In en, this message translates to:
  /// **'{count} notes'**
  String notesCount(int count);

  /// Section header for notes settings
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sectionNotes;

  /// Label for the default category dropdown
  ///
  /// In en, this message translates to:
  /// **'Default Category'**
  String get defaultCategory;

  /// Label for the confirm-delete toggle
  ///
  /// In en, this message translates to:
  /// **'Confirm before deleting'**
  String get confirmBeforeDelete;

  /// Subtitle when confirm-delete is enabled
  ///
  /// In en, this message translates to:
  /// **'Shows a confirmation dialog'**
  String get confirmDeleteOn;

  /// Subtitle when confirm-delete is disabled
  ///
  /// In en, this message translates to:
  /// **'Direct delete without confirmation'**
  String get confirmDeleteOff;

  /// Section header for data settings
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get sectionData;

  /// List tile title for clearing history
  ///
  /// In en, this message translates to:
  /// **'Clear Insights History'**
  String get clearInsightsHistory;

  /// List tile subtitle for clearing history
  ///
  /// In en, this message translates to:
  /// **'Deletes all saved analyses'**
  String get clearInsightsDesc;

  /// List tile title for exporting notes
  ///
  /// In en, this message translates to:
  /// **'Export Notes'**
  String get exportNotes;

  /// List tile subtitle for exporting notes
  ///
  /// In en, this message translates to:
  /// **'Download all your notes as plain text'**
  String get exportNotesDesc;

  /// Section header for about section
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// App version subtitle in the about section
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// List tile title for the GitHub link
  ///
  /// In en, this message translates to:
  /// **'GitHub Repository'**
  String get githubRepo;

  /// List tile subtitle for the GitHub link
  ///
  /// In en, this message translates to:
  /// **'View source code'**
  String get viewSourceCode;

  /// Label for the tech chips section in About
  ///
  /// In en, this message translates to:
  /// **'Technologies'**
  String get technologies;

  /// Title of the clear-history confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Clear Insights History'**
  String get clearInsightsDialogTitle;

  /// Body text of the clear-history confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'All saved AI analysis snapshots will be permanently deleted. This cannot be undone.'**
  String get clearInsightsDialogContent;

  /// Destructive confirm button in clear-history dialog
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearLabel;

  /// Snackbar when export is attempted with no notes
  ///
  /// In en, this message translates to:
  /// **'No notes to export yet.'**
  String get noNotesToExport;

  /// Snackbar after successfully clearing insights history
  ///
  /// In en, this message translates to:
  /// **'Insights history cleared.'**
  String get historyClearedMsg;

  /// Snackbar when the GitHub URL cannot be launched
  ///
  /// In en, this message translates to:
  /// **'Could not open browser.'**
  String get couldNotOpenBrowser;

  /// Snackbar when the export operation throws
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// Snackbar when clear-history throws
  ///
  /// In en, this message translates to:
  /// **'Could not clear history: {error}'**
  String couldNotClearHistory(String error);

  /// AppBar title on FoldersScreen
  ///
  /// In en, this message translates to:
  /// **'Insights History'**
  String get insightsHistoryTitle;

  /// Error message on FoldersScreen
  ///
  /// In en, this message translates to:
  /// **'Could not load history'**
  String get couldNotLoadHistory;

  /// Empty state title on FoldersScreen
  ///
  /// In en, this message translates to:
  /// **'No analyses yet'**
  String get noAnalysesYet;

  /// Empty state description on FoldersScreen
  ///
  /// In en, this message translates to:
  /// **'Go to Insights and tap \"Analyze\" to\ngenerate your first AI analysis.'**
  String get noAnalysesDesc;

  /// CTA button on empty FoldersScreen
  ///
  /// In en, this message translates to:
  /// **'Go to Insights'**
  String get goToInsights;

  /// Title for a snapshot card in history list
  ///
  /// In en, this message translates to:
  /// **'Analysis #{number}'**
  String analysisNumber(int number);

  /// Sublabel for mood stat badge on snapshot card
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get moodLabel;

  /// Sublabel for productivity stat badge on snapshot card
  ///
  /// In en, this message translates to:
  /// **'Productivity'**
  String get productivityLabel;

  /// Sublabel for insights count stat badge on snapshot card
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsLabel;

  /// Large title on InsightsScreen collapsible app bar
  ///
  /// In en, this message translates to:
  /// **'Your Insights'**
  String get yourInsights;

  /// FilledButton label that triggers Gemini analysis
  ///
  /// In en, this message translates to:
  /// **'Analyze'**
  String get analyze;

  /// Tooltip on the share icon button in InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'Share insights'**
  String get shareInsightsTooltip;

  /// Section header on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'Topic Distribution'**
  String get topicDistribution;

  /// Section header on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'AI Highlights'**
  String get aiHighlights;

  /// Section header on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'Weekly Summary'**
  String get weeklySummary;

  /// Section header on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'Goal Tracking'**
  String get goalTracking;

  /// Section header on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// Footer attribution on InsightsScreen dashboard
  ///
  /// In en, this message translates to:
  /// **'Powered by Gemini Pro'**
  String get poweredByGeminiPro;

  /// Loading state title on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'Creating your insights...'**
  String get creatingInsights;

  /// Loading state subtitle on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'Analyzing your notes with AI'**
  String get analyzingNotes;

  /// Error state title on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'Could not generate insights'**
  String get couldNotGenerateInsights;

  /// Retry button label on InsightsScreen error state
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// StatCard label for new insights count
  ///
  /// In en, this message translates to:
  /// **'New Insights'**
  String get newInsightsLabel;

  /// Budget slider value badge (e.g. $10/mo)
  ///
  /// In en, this message translates to:
  /// **'\${amount}/mo'**
  String budgetPerMonth(String amount);

  /// Budget chip text on InsightsScreen
  ///
  /// In en, this message translates to:
  /// **'AI Budget: \${spend} / \$10.00'**
  String aiBudgetLabel(String spend);

  /// Hint text in search bar
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get searchHint;

  /// Empty search state message
  ///
  /// In en, this message translates to:
  /// **'Type to search your notes'**
  String get searchType;

  /// Shown when search returns nothing
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String searchNoResults(String query);

  /// Title of profile customization sheet
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// Label for color picker row in profile sheet
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get profileColorLabel;

  /// Label for initial/emoji field in profile sheet
  ///
  /// In en, this message translates to:
  /// **'Letter or emoji'**
  String get profileInitialLabel;

  /// Hint in the initial/emoji text field
  ///
  /// In en, this message translates to:
  /// **'e.g. A, 😊'**
  String get profileInitialHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
