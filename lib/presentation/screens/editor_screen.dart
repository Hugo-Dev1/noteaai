// ============================================================
// [Presentation Layer] Note Editor Screen
//
// Full rich-text editor with AI action overlay.
// Receives [noteId] from GoRouter path parameter '/editor/:id'.
// null / 'new' → create mode; valid int → edit mode.
//
// Architecture:
//   - ConsumerStatefulWidget: local TextEditingControllers + bool
//     isAiMenuVisible live in the State; Riverpod handles save.
//   - Stack layout: editor content + AiOverlayMenu layered above.
//   - MarkdownToolbar docked at the bottom, above keyboard.
//
// Phase 4: AI overlay callbacks now wired to the real Orchestrator
// via summarizeNotifierProvider, extractTasksNotifierProvider, and
// changeToneNotifierProvider. Results are shown in SnackBars.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noteai/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../providers/ai_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/ai_overlay_menu.dart';
import '../widgets/markdown_editing_controller.dart';
import '../widgets/markdown_toolbar.dart';

// ── Constants ─────────────────────────────────────────────────
const List<String> _kCategories = ['Work', 'Ideas', 'Personal', 'Creative'];

const List<String> _kLanguages = [
  'English',
  'Spanish',
  'French',
  'German',
  'Portuguese',
  'Italian',
  'Chinese',
  'Japanese',
  'Arabic',
  'Russian',
];

/// Screen for creating and editing AI-enhanced notes.
///
/// In create mode ([noteId] == null or 0): empty title + content fields.
/// In edit mode: pre-populated from the notesNotifierProvider data list.
///
/// [isAiMenuVisible] drives the [AiOverlayMenu] overlay visibility.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, this.noteId});

  /// The ID of the note to edit. Null or 0 → new note mode.
  final int? noteId;

  bool get _isEditing => noteId != null && noteId != 0;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late final TextEditingController _titleController;
  late final MarkdownEditingController _contentController;
  bool _isAiMenuVisible = false;
  bool _isPreviewMode = false;
  bool _isSaving = false;
  String _selectedCategory = 'Personal';
  // Stores the content before the last AI replacement so the user can undo.
  String? _previousContent;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = MarkdownEditingController();

    if (widget._isEditing) {
      _loadExistingNote();
    }
  }

  void _loadExistingNote() {
    final notesAsync = ref.read(notesNotifierProvider);
    notesAsync.whenData((notes) {
      final note = notes.where((n) => n.id == widget.noteId).firstOrNull;
      if (note != null && mounted) {
        setState(() {
          _titleController.text = note.title;
          _contentController.text = note.content;
          _selectedCategory = note.category;
        });
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.titleRequired)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final notifier = ref.read(notesNotifierProvider.notifier);
      if (widget._isEditing) {
        await notifier.updateNote(
          id: widget.noteId!,
          title: title,
          content: content,
          category: _selectedCategory,
        );
      } else {
        await notifier.addNote(
          title: title,
          content: content,
          category: _selectedCategory,
        );
      }
      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saveFailed(e.toString()))),
        );
      }
    }
  }

  /// Wraps the current selection (or a placeholder word) with [prefix]/[suffix].
  ///
  /// When text is selected, the selection is replaced with
  /// `prefix + selectedText + suffix`. When the cursor is collapsed (no
  /// selection), the placeholder `'text'` is inserted and fully selected so
  /// the user can immediately type over it.
  void _wrapSelection(
    TextEditingController controller,
    String prefix,
    String suffix,
  ) {
    final selection = controller.selection;
    final text = controller.text;
    if (!selection.isValid) return;

    final int start = selection.start < 0 ? text.length : selection.start;
    final int end = selection.end < 0 ? text.length : selection.end;

    final String selected =
        selection.isCollapsed ? 'text' : text.substring(start, end);

    final String newText =
        text.replaceRange(start, end, '$prefix$selected$suffix');

    // If we inserted a placeholder, select it so the user can type over it.
    final int newStart = start + prefix.length;
    final int newEnd = newStart + selected.length;

    controller.value = TextEditingValue(
      text: newText,
      selection: selection.isCollapsed
          ? TextSelection(baseOffset: newStart, extentOffset: newEnd)
          : TextSelection.collapsed(
              offset: start + prefix.length + selected.length + suffix.length,
            ),
    );
  }

  /// Inserts [token] at the current cursor position (no wrapping).
  ///
  /// Used for block-level tokens such as `\n- ` (bullet list) where there is
  /// no meaningful prefix/suffix pair to wrap around selected text.
  void _insertAtCursor(TextEditingController controller, String token) {
    final selection = controller.selection;
    final text = controller.text;
    final int pos = selection.start < 0 ? text.length : selection.start;
    final String newText = text.replaceRange(pos, pos, token);
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: pos + token.length),
    );
  }

  /// Saves current content as undoable snapshot, then replaces it with [newContent].
  void _replaceContentWithUndo(String newContent) {
    setState(() {
      _previousContent = _contentController.text;
      _contentController.text = newContent;
    });
  }

  /// Restores the content saved before the last AI replacement.
  void _undoAiReplacement() {
    if (_previousContent == null) return;
    setState(() {
      _contentController.text = _previousContent!;
      _previousContent = null;
    });
  }

  // ── AI Action Handlers ────────────────────────────────────────

  /// Triggers summarization and shows the result in a SnackBar.
  Future<void> _handleSummarize() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isAiMenuVisible = false);

    final content = _contentController.text;
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.writeSomethingFirst)),
      );
      return;
    }

    await ref.read(summarizeNotifierProvider.notifier).summarize(content);

    if (!mounted) return;
    final state = ref.read(summarizeNotifierProvider);
    switch (state) {
      case AiActionSuccess(:final result):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result),
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: l10n.copyLabel,
              onPressed: () {
                // Content is already readable in the SnackBar.
              },
            ),
          ),
        );
      case AiActionError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.summarizeFailed(message)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      default:
        break;
    }
  }

  /// Extracts tasks from the note and shows them as a bulleted SnackBar.
  Future<void> _handleExtractTasks() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isAiMenuVisible = false);

    final content = _contentController.text;
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.writeSomethingFirst)),
      );
      return;
    }

    await ref.read(extractTasksNotifierProvider.notifier).extract(content);

    if (!mounted) return;
    final state = ref.read(extractTasksNotifierProvider);
    switch (state) {
      case AiActionSuccess(:final result):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.tasksLabel}\n$result'),
            duration: const Duration(seconds: 6),
          ),
        );
      case AiActionError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.tasksFailed(message)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      default:
        break;
    }
  }

  /// Changes the note tone to 'professional' and shows the result.
  Future<void> _handleChangeTone() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isAiMenuVisible = false);

    final content = _contentController.text;
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.writeSomethingFirst)),
      );
      return;
    }

    await ref.read(changeToneNotifierProvider.notifier).changeTone(
          noteContent: content,
          targetTone: 'professional',
        );

    if (!mounted) return;
    final state = ref.read(changeToneNotifierProvider);
    switch (state) {
      case AiActionSuccess(:final result):
        _replaceContentWithUndo(result);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.toneUpdated),
            action: SnackBarAction(
              label: l10n.undoLabel,
              onPressed: _undoAiReplacement,
            ),
          ),
        );
      case AiActionError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.toneFailed(message)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      default:
        break;
    }
  }

  /// Expands the note content into a well-developed paragraph.
  Future<void> _handleExpand() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isAiMenuVisible = false);

    final content = _contentController.text;
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.writeSomethingFirst)),
      );
      return;
    }

    await ref.read(expandNotifierProvider.notifier).expand(content);

    if (!mounted) return;
    final state = ref.read(expandNotifierProvider);
    switch (state) {
      case AiActionSuccess(:final result):
        _replaceContentWithUndo(result);
        setState(() => _isPreviewMode = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.ideaExpanded),
            action: SnackBarAction(
              label: l10n.undoLabel,
              onPressed: _undoAiReplacement,
            ),
          ),
        );
      case AiActionError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.expandFailed(message)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      default:
        break;
    }
  }

  /// Fixes grammar/spelling in the note content.
  Future<void> _handleFixGrammar() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isAiMenuVisible = false);

    final content = _contentController.text;
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.writeSomethingFirst)),
      );
      return;
    }

    await ref.read(fixGrammarNotifierProvider.notifier).fixGrammar(content);

    if (!mounted) return;
    final state = ref.read(fixGrammarNotifierProvider);
    switch (state) {
      case AiActionSuccess(:final result):
        _replaceContentWithUndo(result);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.grammarFixed),
            action: SnackBarAction(
              label: l10n.undoLabel,
              onPressed: _undoAiReplacement,
            ),
          ),
        );
      case AiActionError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.grammarFailed(message)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      default:
        break;
    }
  }

  /// Formats the note content as clean structured markdown.
  Future<void> _handleFormatText() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isAiMenuVisible = false);

    final content = _contentController.text;
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.writeSomethingFirst)),
      );
      return;
    }

    await ref.read(formatTextNotifierProvider.notifier).format(content);

    if (!mounted) return;
    final state = ref.read(formatTextNotifierProvider);
    switch (state) {
      case AiActionSuccess(:final result):
        _replaceContentWithUndo(result);
        setState(() => _isPreviewMode = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.formatSuccess),
            action: SnackBarAction(
              label: l10n.undoLabel,
              onPressed: _undoAiReplacement,
            ),
          ),
        );
      case AiActionError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.formatFailed(message)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      default:
        break;
    }
  }

  /// Translates the note content using the language saved in Settings.
  Future<void> _handleTranslate() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isAiMenuVisible = false);

    final content = _contentController.text;
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.writeSomethingFirst)),
      );
      return;
    }

    // Use the language the user configured in Settings (English or Spanish).
    final language = ref.read(settingsProvider).defaultLanguage;

    await ref
        .read(translateNotifierProvider.notifier)
        .translate(content, language);

    if (!mounted) return;
    final state = ref.read(translateNotifierProvider);
    switch (state) {
      case AiActionSuccess(:final result):
        _replaceContentWithUndo(result);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.translateSuccess(language)),
            action: SnackBarAction(
              label: l10n.undoLabel,
              onPressed: _undoAiReplacement,
            ),
          ),
        );
      case AiActionError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.translateFailed(message)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Listen for loading state to show a progress indicator in the AppBar.
    final summarizeState = ref.watch(summarizeNotifierProvider);
    final extractState = ref.watch(extractTasksNotifierProvider);
    final toneState = ref.watch(changeToneNotifierProvider);
    final expandState = ref.watch(expandNotifierProvider);
    final grammarState = ref.watch(fixGrammarNotifierProvider);
    final translateState = ref.watch(translateNotifierProvider);
    final formatState = ref.watch(formatTextNotifierProvider);
    final isAiLoading = summarizeState is AiActionLoading ||
        extractState is AiActionLoading ||
        toneState is AiActionLoading ||
        expandState is AiActionLoading ||
        grammarState is AiActionLoading ||
        translateState is AiActionLoading ||
        formatState is AiActionLoading;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        surfaceTintColor: colorScheme.surface,
        titleSpacing: 0,
        title: Text(
          widget._isEditing ? l10n.editNote : l10n.newNote,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          // Undo AI replacement button — only shown after an AI rewrite
          if (_previousContent != null)
            IconButton(
              icon: const Icon(Icons.undo_rounded),
              tooltip: l10n.revertTooltip,
              onPressed: _undoAiReplacement,
            ),
          // Category selector
          PopupMenuButton<String>(
            initialValue: _selectedCategory,
            tooltip: l10n.categoryTooltip,
            icon: Chip(
              label: Text(
                _selectedCategory,
                style: const TextStyle(fontSize: 12),
              ),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            onSelected: (val) => setState(() => _selectedCategory = val),
            itemBuilder: (_) => _kCategories
                .map(
                  (cat) => PopupMenuItem(value: cat, child: Text(cat)),
                )
                .toList(),
          ),
          // AI sparkle button
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.auto_awesome),
              color: colorScheme.onPrimaryContainer,
              tooltip: l10n.aiActionsTooltip,
              onPressed: () =>
                  setState(() => _isAiMenuVisible = !_isAiMenuVisible),
            ),
          ),
          // Save button
          IconButton(
            icon: const Icon(Icons.check_rounded),
            tooltip: l10n.saveTooltip,
            onPressed: _save,
          ),
          const SizedBox(width: 4),
        ],
      ),
      // ── Markdown toolbar in bottomNavigationBar slot ──────
      // SafeArea(bottom: true) absorbs the system navigation bar height,
      // preventing the 80-px bottom overflow on Android gesture-nav devices.
      bottomNavigationBar: SafeArea(
        top: false,
        child: MarkdownToolbar(
          isPreviewActive: _isPreviewMode,
          onBold: () => _wrapSelection(_contentController, '**', '**'),
          onItalic: () => _wrapSelection(_contentController, '_', '_'),
          onBulletList: () => _insertAtCursor(_contentController, '\n- '),
          onLink: () => _wrapSelection(_contentController, '[', '](url)'),
          onImage: () => _wrapSelection(_contentController, '![', '](url)'),
          onPreview: () => setState(() => _isPreviewMode = !_isPreviewMode),
        ),
      ),
      body: Stack(
        children: [
          // ── Main editor content ─────────────────────────────
          Column(
            children: [
              Divider(
                height: 1,
                color: colorScheme.outline.withAlpha(51),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Title field ─────────────────────────
                      TextField(
                        controller: _titleController,
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.titleHint,
                          hintStyle: textTheme.headlineMedium?.copyWith(
                            color: colorScheme.onSurface.withAlpha(77),
                            fontWeight: FontWeight.w700,
                          ),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.text,
                      ),

                      const SizedBox(height: 8),
                      Divider(color: colorScheme.outline.withAlpha(51)),
                      const SizedBox(height: 12),

                      // ── Content field / Preview ──────────────
                      if (_isPreviewMode)
                        _contentController.text.trim().isEmpty
                            ? Text(
                                l10n.nothingToPreview,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.onSurface.withAlpha(77),
                                  height: 1.65,
                                ),
                              )
                            : MarkdownBody(
                                data: _contentController.text,
                                styleSheet: MarkdownStyleSheet.fromTheme(
                                  Theme.of(context),
                                ).copyWith(
                                  p: textTheme.bodyLarge?.copyWith(height: 1.65),
                                ),
                              )
                      else
                        TextField(
                          controller: _contentController,
                          style: textTheme.bodyLarge?.copyWith(height: 1.65),
                          decoration: InputDecoration(
                            hintText: l10n.contentHint,
                            hintStyle: textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurface.withAlpha(77),
                              height: 1.65,
                            ),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          maxLines: null,
                          minLines: 20,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── AI loading overlay ───────────────────────────────
          if (isAiLoading)
            Positioned.fill(
              child: AbsorbPointer(
                child: Container(
                  color: colorScheme.surface.withAlpha(230),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 56,
                          color: colorScheme.primary,
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scaleXY(
                              begin: 0.85,
                              end: 1.15,
                              duration: 900.ms,
                              curve: Curves.easeInOut,
                            )
                            .then()
                            .shimmer(
                              duration: 1200.ms,
                              color: colorScheme.primaryContainer,
                            ),
                        const SizedBox(height: 24),
                        Text(
                          'AI is working...',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'This may take a few seconds',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withAlpha(153),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // ── AI Overlay Menu ─────────────────────────────────
          AiOverlayMenu(
            isVisible: _isAiMenuVisible,
            onClose: () => setState(() => _isAiMenuVisible = false),
            onSummarize: _handleSummarize,
            onExtractTasks: _handleExtractTasks,
            onChangeTone: _handleChangeTone,
            onExpand: _handleExpand,
            onFixGrammar: _handleFixGrammar,
            onTranslate: _handleTranslate,
            onFormatText: _handleFormatText,
          ),
        ],
      ),
    );
  }
}

