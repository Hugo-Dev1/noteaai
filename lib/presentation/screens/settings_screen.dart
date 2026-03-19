// ============================================================
// [Presentation Layer] Settings Screen
//
// Full-featured user preferences panel built with Material 3
// and flutter_animate staggered entrance animations.
//
// Sections:
//   1. Appearance  — ThemeMode selector (System / Light / Dark)
//   2. AI          — Budget cap, translate language, insights note count
//   3. Notes       — Default category, confirm-before-delete toggle
//   4. Data        — Clear insights history, export all notes as text
//   5. About       — App version, GitHub link, tech credits
//
// Architecture:
//   - ConsumerStatefulWidget: needed to manage local dialog/snackbar state
//     without polluting the global settings state with transient UI flags.
//   - ref.watch(settingsProvider): drives reactive UI re-renders on change.
//   - ref.read(settingsProvider.notifier): fires mutations from callbacks,
//     NEVER from inside build() per Riverpod best practices.
//   - All settings are persisted immediately via SettingsNotifier which
//     delegates to SharedPreferences under the hood.
//
// Animations:
//   Each settings section fades in + slides up with a staggered delay
//   (index * 80ms) creating a cascading entrance effect on screen open.
// ============================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noteai/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/ai_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';

// ── Layout / animation constants ────────────────────────────
const double _kSectionSpacing    = 8.0;
const double _kItemBorderRadius  = 16.0;
const double _kSectionPadding    = 16.0;
const Duration _kEnterDuration   = Duration(milliseconds: 380);
const double _kSlideBegin        = 0.18;

// ── External links ───────────────────────────────────────────
const String _kGitHubUrl = 'https://github.com';
const String _kAppVersion = '1.0.0';

/// Full-page settings screen for NoteAI.
///
/// Uses [ConsumerStatefulWidget] because it needs [BuildContext] available
/// inside async callbacks (confirmations, snackbars) and because local
/// ephemeral state (e.g., export loading flag) does not belong in Riverpod.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isExporting = false;

  // ── Navigation ───────────────────────────────────────────────

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  // ── Actions ──────────────────────────────────────────────────

  /// Exports all notes as plain text and opens the OS share sheet.
  Future<void> _exportNotes() async {
    if (_isExporting) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isExporting = true);

    try {
      final notesAsync = ref.read(notesNotifierProvider);
      final notes = notesAsync.valueOrNull ?? [];

      if (notes.isEmpty) {
        if (!mounted) return;
        _showSnackBar(l10n.noNotesToExport);
        return;
      }

      // Build a human-readable plain-text export.
      final buffer = StringBuffer();
      buffer.writeln('Notea AI — Exported Notes');
      buffer.writeln('Export date: ${DateTime.now().toLocal()}');
      buffer.writeln('═' * 40);

      for (final note in notes) {
        buffer.writeln();
        buffer.writeln('📝 ${note.title}');
        buffer.writeln('Category: ${note.category}');
        buffer.writeln('Created:  ${note.createdAt.toLocal()}');
        buffer.writeln('─' * 30);
        buffer.writeln(note.content);
        if (note.summary != null && note.summary!.isNotEmpty) {
          buffer.writeln();
          buffer.writeln('AI Summary: ${note.summary}');
        }
        buffer.writeln();
      }

      // Write to a temp file so share_plus can attach it on desktop platforms.
      final dir  = await getTemporaryDirectory();
      final file = File('${dir.path}/noteai_export.txt');
      await file.writeAsString(buffer.toString());

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/plain')],
        subject: 'Notea AI Notes Export',
      );
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(AppLocalizations.of(context)!.exportFailed(e.toString()));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  /// Shows a confirmation dialog then clears all insights history.
  Future<void> _clearInsightsHistory() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearInsightsDialogTitle),
        content: Text(l10n.clearInsightsDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.clearLabel),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Delete the persisted insights_history.json file.
      final dir  = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/insights_history.json');
      if (await file.exists()) await file.delete();

      // Reset the in-memory history provider so the insights screen
      // reverts to mock data on next visit.
      ref.invalidate(insightsHistoryProvider);

      if (!mounted) return;
      _showSnackBar(AppLocalizations.of(context)!.historyClearedMsg);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(AppLocalizations.of(context)!.couldNotClearHistory(e.toString()));
    }
  }

  /// Launches the GitHub repository URL in the default browser.
  Future<void> _openGitHub() async {
    final uri = Uri.parse(_kGitHubUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      _showSnackBar(AppLocalizations.of(context)!.couldNotOpenBrowser);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Watch the entire settings state — the whole screen rebuilds on any change.
    // This is intentional: all sections display the current value as a subtitle
    // and must stay in sync. The widget is lightweight enough that a full rebuild
    // costs less than splitting into many fine-grained watches.
    final settings    = ref.watch(settingsProvider);
    // Also watch the locale directly so the screen rebuilds its l10n strings
    // immediately when the user picks a new language (before the router
    // propagates the new Locale through the widget tree).
    ref.watch(settingsProvider.select((s) => s.defaultLanguage));
    final colorScheme = Theme.of(context).colorScheme;

    // Resolve the theme mode label at build time using localized strings.
    String themeModeLabel(ThemeMode mode) => switch (mode) {
      ThemeMode.system => l10n.themeFollowsDevice,
      ThemeMode.light  => l10n.themeAlwaysLight,
      ThemeMode.dark   => l10n.themeAlwaysDark,
    };

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App Bar ──────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: colorScheme.surface,
            surfaceTintColor: colorScheme.surface,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back',
              onPressed: _goBack,
            ),
            title: Text(
              l10n.settingsTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),

          // ── Content ──────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              _kSectionPadding,
              8,
              _kSectionPadding,
              96,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Section 0 — Appearance
                _AppearanceSection(
                  currentMode: settings.themeMode,
                  themeModeLabel: themeModeLabel(settings.themeMode),
                  onChanged: (mode) =>
                      ref.read(settingsProvider.notifier).setThemeMode(mode),
                )
                    .animate(delay: (0 * 80).ms)
                    .fadeIn(duration: _kEnterDuration, curve: Curves.easeOut)
                    .slideY(
                      begin: _kSlideBegin,
                      end: 0,
                      duration: _kEnterDuration,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: _kSectionSpacing),

                // Section 1 — AI
                _AiSection(
                  budgetLimit: settings.budgetLimit,
                  defaultLanguage: settings.defaultLanguage,
                  notesToAnalyze: settings.notesToAnalyze,
                  onBudgetChanged: (v) =>
                      ref.read(settingsProvider.notifier).setBudgetLimit(v),
                  onLanguageChanged: (v) =>
                      ref.read(settingsProvider.notifier).setDefaultLanguage(v),
                  onNotesAnalyzeChanged: (v) =>
                      ref.read(settingsProvider.notifier).setNotesToAnalyze(v),
                )
                    .animate(delay: (1 * 80).ms)
                    .fadeIn(duration: _kEnterDuration, curve: Curves.easeOut)
                    .slideY(
                      begin: _kSlideBegin,
                      end: 0,
                      duration: _kEnterDuration,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: _kSectionSpacing),

                // Section 2 — Notes
                _NotesSection(
                  defaultCategory: settings.defaultCategory,
                  confirmDelete: settings.confirmDelete,
                  onCategoryChanged: (v) =>
                      ref.read(settingsProvider.notifier).setDefaultCategory(v),
                  onConfirmDeleteChanged: (v) =>
                      ref.read(settingsProvider.notifier).setConfirmDelete(v),
                )
                    .animate(delay: (2 * 80).ms)
                    .fadeIn(duration: _kEnterDuration, curve: Curves.easeOut)
                    .slideY(
                      begin: _kSlideBegin,
                      end: 0,
                      duration: _kEnterDuration,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: _kSectionSpacing),

                // Section 3 — Data
                _DataSection(
                  isExporting: _isExporting,
                  onClearInsights: _clearInsightsHistory,
                  onExportNotes: _exportNotes,
                )
                    .animate(delay: (3 * 80).ms)
                    .fadeIn(duration: _kEnterDuration, curve: Curves.easeOut)
                    .slideY(
                      begin: _kSlideBegin,
                      end: 0,
                      duration: _kEnterDuration,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: _kSectionSpacing),

                // Section 4 — About
                _AboutSection(onOpenGitHub: _openGitHub)
                    .animate(delay: (4 * 80).ms)
                    .fadeIn(duration: _kEnterDuration, curve: Curves.easeOut)
                    .slideY(
                      begin: _kSlideBegin,
                      end: 0,
                      duration: _kEnterDuration,
                      curve: Curves.easeOut,
                    ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Section widgets
//
// Each section is a self-contained StatelessWidget that receives
// its current values and callbacks via constructor parameters.
// This makes each section independently testable and keeps the
// parent _SettingsScreenState lean.
// ============================================================

// ── Shared helpers ───────────────────────────────────────────

/// Section container with a bold header and a card-style background.
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String         title;
  final IconData       icon;
  final List<Widget>   children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme   = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header row
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            children: [
              Icon(icon, size: 18, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.primary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        // Card container
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(_kItemBorderRadius),
            border: Border.all(
              color: colorScheme.outlineVariant.withAlpha(80),
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

/// Thin divider used between ListTile items inside a section card.
class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 56,
      endIndent: 16,
      color: Theme.of(context).colorScheme.outlineVariant.withAlpha(60),
    );
  }
}

// ── Section 1: Appearance ─────────────────────────────────────

/// Widget for the Appearance settings section.
///
/// Displays a segmented-button-style theme selector for System / Light / Dark.
/// The currently active mode is highlighted with a filled chip style.
class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection({
    required this.currentMode,
    required this.themeModeLabel,
    required this.onChanged,
  });

  final ThemeMode               currentMode;
  /// Pre-resolved localized description of the current mode (e.g. "Always dark").
  final String                  themeModeLabel;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _SectionCard(
      title: l10n.sectionAppearance,
      icon: Icons.palette_outlined,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Icon(
                Icons.brightness_medium_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appTheme,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      themeModeLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withAlpha(140),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Theme mode segmented selector
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SegmentedButton<ThemeMode>(
            expandedInsets: EdgeInsets.zero,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.themeSystem),
                icon: const Icon(Icons.phone_android_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.themeLight),
                icon: const Icon(Icons.light_mode_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(l10n.themeDark),
                icon: const Icon(Icons.dark_mode_outlined),
              ),
            ],
            selected: {currentMode},
            onSelectionChanged: (set) => onChanged(set.first),
          ),
        ),
      ],
    );
  }
}

// ── Section 2: AI ─────────────────────────────────────────────

/// Widget for the AI settings section.
///
/// Contains sliders and a dropdown that control how Gemini is invoked.
/// Values are passed down as primitives; callbacks bubble changes up so
/// this widget remains stateless and trivially testable.
class _AiSection extends StatelessWidget {
  const _AiSection({
    required this.budgetLimit,
    required this.defaultLanguage,
    required this.notesToAnalyze,
    required this.onBudgetChanged,
    required this.onLanguageChanged,
    required this.onNotesAnalyzeChanged,
  });

  final double                budgetLimit;
  final String                defaultLanguage;
  final int                   notesToAnalyze;
  final ValueChanged<double>  onBudgetChanged;
  final ValueChanged<String>  onLanguageChanged;
  final ValueChanged<int>     onNotesAnalyzeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return _SectionCard(
      title: l10n.sectionAI,
      icon: Icons.auto_awesome_outlined,
      children: [
        // ── Budget slider ──────────────────────────────────────
        _SliderTile(
          icon: Icons.attach_money,
          label: l10n.monthlyBudget,
          value: budgetLimit,
          min: 1,
          max: 20,
          divisions: 19,
          displayValue: '\$${l10n.budgetPerMonth(budgetLimit.toStringAsFixed(0))}',
          onChanged: onBudgetChanged,
          activeColor: colorScheme.tertiary,
        ),

        const _SettingsDivider(),

        // ── Default translate language ─────────────────────────
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: Icon(
            Icons.translate_outlined,
            color: colorScheme.onSurfaceVariant,
          ),
          title: Text(l10n.translateLanguage),
          subtitle: Text(
            defaultLanguage,
            style: TextStyle(color: colorScheme.onSurface.withAlpha(140)),
          ),
          trailing: _DropdownField<String>(
            value: defaultLanguage,
            items: kSupportedLanguages,
            onChanged: (v) => onLanguageChanged(v!),
          ),
        ),

        const _SettingsDivider(),

        // ── Notes to analyze slider ────────────────────────────
        _SliderTile(
          icon: Icons.bar_chart_outlined,
          label: l10n.notesForInsights,
          value: notesToAnalyze.toDouble(),
          min: 5,
          max: 50,
          divisions: 45,
          displayValue: l10n.notesCount(notesToAnalyze),
          onChanged: (v) => onNotesAnalyzeChanged(v.round()),
          activeColor: colorScheme.primary,
        ),
      ],
    );
  }
}

// ── Section 3: Notes ──────────────────────────────────────────

/// Widget for the Notes settings section.
class _NotesSection extends StatelessWidget {
  const _NotesSection({
    required this.defaultCategory,
    required this.confirmDelete,
    required this.onCategoryChanged,
    required this.onConfirmDeleteChanged,
  });

  final String               defaultCategory;
  final bool                 confirmDelete;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<bool>   onConfirmDeleteChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return _SectionCard(
      title: l10n.sectionNotes,
      icon: Icons.note_alt_outlined,
      children: [
        // ── Default category dropdown ──────────────────────────
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: Icon(
            Icons.folder_outlined,
            color: colorScheme.onSurfaceVariant,
          ),
          title: Text(l10n.defaultCategory),
          subtitle: Text(
            defaultCategory,
            style: TextStyle(color: colorScheme.onSurface.withAlpha(140)),
          ),
          trailing: _DropdownField<String>(
            value: defaultCategory,
            items: kNoteCategories,
            onChanged: (v) => onCategoryChanged(v!),
          ),
        ),

        const _SettingsDivider(),

        // ── Confirm before delete toggle ───────────────────────
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          secondary: Icon(
            Icons.delete_outline,
            color: colorScheme.onSurfaceVariant,
          ),
          title: Text(l10n.confirmBeforeDelete),
          subtitle: Text(
            confirmDelete ? l10n.confirmDeleteOn : l10n.confirmDeleteOff,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colorScheme.onSurface.withAlpha(140)),
          ),
          value: confirmDelete,
          onChanged: onConfirmDeleteChanged,
          activeColor: colorScheme.primary,        // ignore: deprecated_member_use
        ),
      ],
    );
  }
}

// ── Section 4: Data ───────────────────────────────────────────

/// Widget for the Data settings section.
///
/// Provides destructive/export actions that are visually distinguished
/// from the passive settings above.
class _DataSection extends StatelessWidget {
  const _DataSection({
    required this.isExporting,
    required this.onClearInsights,
    required this.onExportNotes,
  });

  final bool         isExporting;
  final VoidCallback onClearInsights;
  final VoidCallback onExportNotes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return _SectionCard(
      title: l10n.sectionData,
      icon: Icons.storage_outlined,
      children: [
        // ── Clear insights history ─────────────────────────────
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: Icon(
            Icons.history_outlined,
            color: colorScheme.error,
          ),
          title: Text(
            l10n.clearInsightsHistory,
            style: TextStyle(color: colorScheme.error),
          ),
          subtitle: Text(
            l10n.clearInsightsDesc,
            style: TextStyle(color: colorScheme.error.withAlpha(160)),
          ),
          trailing: Icon(
            Icons.chevron_right,
            color: colorScheme.error.withAlpha(160),
          ),
          onTap: onClearInsights,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_kItemBorderRadius),
          ),
        ),

        const _SettingsDivider(),

        // ── Export notes ───────────────────────────────────────
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: Icon(
            Icons.upload_file_outlined,
            color: colorScheme.onSurfaceVariant,
          ),
          title: Text(l10n.exportNotes),
          subtitle: Text(
            l10n.exportNotesDesc,
            style: TextStyle(color: colorScheme.onSurface.withAlpha(140)),
          ),
          trailing: isExporting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: colorScheme.primary,
                  ),
                )
              : Icon(Icons.share_outlined, color: colorScheme.onSurfaceVariant),
          onTap: isExporting ? null : onExportNotes,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_kItemBorderRadius),
          ),
        ),
      ],
    );
  }
}

// ── Section 5: About ──────────────────────────────────────────

/// Widget for the About section.
///
/// Displays static app metadata and external links. No Riverpod access
/// needed — this section is entirely presentational.
class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.onOpenGitHub});

  final VoidCallback onOpenGitHub;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme   = Theme.of(context).textTheme;

    return _SectionCard(
      title: l10n.sectionAbout,
      icon: Icons.info_outline,
      children: [
        // ── App version ────────────────────────────────────────
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.auto_awesome,
              color: colorScheme.onPrimaryContainer,
              size: 20,
            ),
          ),
          title: const Text('Notea AI'),
          subtitle: Text(
            l10n.appVersion(_kAppVersion),
            style: TextStyle(color: colorScheme.onSurface.withAlpha(140)),
          ),
        ),

        const _SettingsDivider(),

        // ── GitHub link ────────────────────────────────────────
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Icon(Icons.code, color: colorScheme.onSurfaceVariant),
          title: Text(l10n.githubRepo),
          subtitle: Text(
            l10n.viewSourceCode,
            style: TextStyle(color: colorScheme.onSurface.withAlpha(140)),
          ),
          trailing: Icon(
            Icons.open_in_new,
            size: 18,
            color: colorScheme.primary,
          ),
          onTap: onOpenGitHub,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_kItemBorderRadius),
          ),
        ),

        const _SettingsDivider(),

        // ── Technologies ───────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.layers_outlined,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.technologies,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _TechChip(label: 'Flutter'),
                  _TechChip(label: 'Gemini AI'),
                  _TechChip(label: 'Clean Architecture'),
                  _TechChip(label: 'Riverpod'),
                  _TechChip(label: 'Isar DB'),
                  _TechChip(label: 'Material 3'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Reusable sub-widgets ─────────────────────────────────────

/// Small chip that displays a technology name in the About section.
class _TechChip extends StatelessWidget {
  const _TechChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withAlpha(160),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.primary.withAlpha(60),
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

/// A compact dropdown that fits inside a ListTile's trailing slot.
///
/// Generic over [T] so it works for both String dropdowns in this screen.
class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T               value;
  final List<T>         items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          borderRadius: BorderRadius.circular(12),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    item.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// A ListTile with an embedded Slider for numeric range settings.
///
/// Displays the [displayValue] string as the subtitle so the user always
/// sees the current value without needing a separate label widget.
class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.displayValue,
    required this.onChanged,
    required this.activeColor,
  });

  final IconData         icon;
  final String           label;
  final double           value;
  final double           min;
  final double           max;
  final int              divisions;
  final String           displayValue;
  final ValueChanged<double> onChanged;
  final Color            activeColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: colorScheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              // Current value badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: activeColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  displayValue,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: activeColor,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: displayValue,
            activeColor: activeColor,
            inactiveColor: activeColor.withAlpha(40),
            onChanged: onChanged,
          ),
          // Min / max labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  min == min.roundToDouble()
                      ? min.toInt().toString()
                      : min.toString(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurface.withAlpha(100),
                      ),
                ),
                Text(
                  max == max.roundToDouble()
                      ? max.toInt().toString()
                      : max.toString(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurface.withAlpha(100),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
