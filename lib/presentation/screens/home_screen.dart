// ============================================================
// [Presentation Layer] Home Screen
//
// Main screen showing the note grid with category filters and
// the AI Magic FAB. Uses CustomScrollView + SliverGrid for
// responsive layout and staggered flutter_animate entry animations.
//
// Architecture:
//   - ConsumerStatefulWidget: needed to maintain local _selectedCategory
//     in sync with [selectedCategoryProvider] and drive the filter row.
//   - notesNotifierProvider: AsyncValue<List<Note>> drives the grid.
//   - Mock data fallback: shown when DB is empty during development.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noteai/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/note.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/ai_magic_fab.dart';
import '../widgets/category_filter_chip.dart';
import '../widgets/note_card.dart';

// ── Layout constants ──────────────────────────────────────────
// _kCategories is now built dynamically in build() using localized strings.
const double _kGridSpacing = 12.0;
const double _kGridAspectRatio = 0.72;
const int _kSkeletonCount = 4;

// ── Profile color palette ─────────────────────────────────────
// Eight Material-toned swatches shown in the profile customization sheet.
const List<int> _kProfileColors = [
  0xFF6750A4, // Purple
  0xFF0061A4, // Blue
  0xFF006E1C, // Green
  0xFFB82E00, // Red
  0xFF7D5260, // Pink
  0xFF006874, // Teal
  0xFF8B5000, // Amber
  0xFF455A64, // Blue Grey
];

// ── Mock data (shown when DB is empty during development) ─────
final List<Note> _kMockNotes = [
  Note(
    id: 1,
    title: 'Project Ideas',
    content: 'Brainstorming session for Q2 product roadmap',
    category: 'Work',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
    summary: 'Key ideas for next quarter planning and market expansion',
  ),
  Note(
    id: 2,
    title: 'Weekly Review',
    content: 'Things that went well this week and areas to improve',
    category: 'Personal',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    summary: 'Positive week with good progress on side projects',
  ),
  Note(
    id: 3,
    title: 'App Architecture',
    content: 'Notes on Clean Architecture patterns and DDD principles',
    category: 'Ideas',
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    updatedAt: DateTime.now().subtract(const Duration(days: 3)),
    summary: 'Domain-driven design concepts applied to Flutter apps',
  ),
  Note(
    id: 4,
    title: 'Meeting Notes',
    content: 'Action items from team standup. Sprint velocity is up 20%.',
    category: 'Work',
    createdAt: DateTime.now().subtract(const Duration(days: 4)),
    updatedAt: DateTime.now().subtract(const Duration(days: 4)),
  ),
  Note(
    id: 5,
    title: 'Album Artwork Concept',
    content: 'Neo-brutalist aesthetic with futuristic typography for the EP',
    category: 'Creative',
    createdAt: DateTime.now().subtract(const Duration(days: 7)),
    updatedAt: DateTime.now().subtract(const Duration(days: 7)),
    summary: 'Synth-wave visual identity: dark palette, bold glyphs',
  ),
  Note(
    id: 6,
    title: 'Weekend Hiking Trip',
    content: 'Planning for the trail segment. Gear list finalized.',
    category: 'Personal',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    summary: 'Ultralight stove, solar panel, and navigation app sorted',
  ),
];

/// Main screen that displays the notes grid with category filters.
///
/// Uses [ConsumerStatefulWidget] to maintain the [_selectedIndex] for
/// the bottom navigation bar locally while watching Riverpod providers
/// for note data and selected category state.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _bottomNavIndex = 0;
  bool _seeded = false;
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    // Seed test notes after the first frame so providers are ready.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_seeded) return;
      _seeded = true;
      await ref.read(notesNotifierProvider.notifier).seedTestNotes();
    });
  }

  void _onNavTap(int index) {
    if (index == 1) {
      context.push('/insights');
      return;
    }
    if (index == 2) {
      context.push('/folders');
      return;
    }
    if (index == 3) {
      // Navigate to the Settings screen via GoRouter so the back button
      // on SettingsScreen returns here correctly.
      context.push('/settings');
      return;
    }
    setState(() => _bottomNavIndex = index);
  }

  void _navigateToEditor({int? noteId}) {
    context.push('/editor/${noteId ?? 'new'}');
  }

  Future<bool> _onWillPop() async {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    if (_lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.backToExit),
          duration: const Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notesAsync = ref.watch(notesNotifierProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Profile avatar — select only the two relevant fields to avoid
    // rebuilding the entire HomeScreen when unrelated settings change.
    final profile = ref.watch(
      settingsProvider.select((s) => (s.profileColorValue, s.profileInitial)),
    );
    final profileColor = Color(profile.$1);
    final profileInitial = profile.$2;

    // Build the category list dynamically so labels are localized.
    // The internal category keys used for filtering remain English-language
    // identifiers stored in the DB; only the displayed chip labels change.
    final categories = [
      l10n.categoryAll,
      l10n.categoryWork,
      l10n.categoryIdeas,
      l10n.categoryPersonal,
      l10n.categoryCreative,
    ];

    // Map from localized label back to the canonical English key used in the DB.
    // This allows category filter comparisons to work independently of locale.
    final categoryKeys = {
      l10n.categoryAll: 'All',
      l10n.categoryWork: 'Work',
      l10n.categoryIdeas: 'Ideas',
      l10n.categoryPersonal: 'Personal',
      l10n.categoryCreative: 'Creative',
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          // ignore: use_build_context_synchronously
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────────────────
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: colorScheme.surface,
            surfaceTintColor: colorScheme.surface,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    color: colorScheme.onPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: l10n.searchTooltip,
                onPressed: () {
                  final notes =
                      ref.read(notesNotifierProvider).valueOrNull ??
                      _kMockNotes;
                  showSearch<int?>(
                    context: context,
                    delegate: _NoteSearchDelegate(
                      notes: notes,
                      l10n: AppLocalizations.of(context)!,
                    ),
                  ).then((noteId) {
                    if (noteId != null && mounted) {
                      _navigateToEditor(noteId: noteId);
                    }
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: () => _showProfileSheet(context),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: profileColor,
                    child: Text(
                      profileInitial,
                      style: TextStyle(
                        fontSize: profileInitial.length > 1 ? 12 : 14,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Category filter row ──────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final localizedLabel = categories[index];
                  final canonicalKey = categoryKeys[localizedLabel] ?? localizedLabel;
                  return CategoryFilterChip(
                    label: localizedLabel,
                    isSelected: selectedCategory == canonicalKey,
                    onTap: () => ref
                        .read(selectedCategoryProvider.notifier)
                        .select(canonicalKey),
                  );
                },
              ),
            ),
          ),

          // ── Notes grid ──────────────────────────────────────
          notesAsync.when(
            loading: () => _buildSkeletonGrid(),
            error: (error, _) => _buildErrorSliver(error),
            data: (notes) {
              // Use mock data when DB is empty during development.
              final displayNotes = notes.isEmpty ? _kMockNotes : notes;

              // Apply category filter using the canonical English key.
              final filtered = selectedCategory == 'All'
                  ? displayNotes
                  : displayNotes
                      .where(
                        (n) =>
                            n.category.toLowerCase() ==
                            selectedCategory.toLowerCase(),
                      )
                      .toList();

              if (filtered.isEmpty) {
                return _buildEmptySliver(selectedCategory);
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, rowIndex) {
                      final leftIndex = rowIndex * 2;
                      final rightIndex = leftIndex + 1;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: _kGridSpacing),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: NoteCard(
                                  note: filtered[leftIndex],
                                  onTap: () => _navigateToEditor(
                                      noteId: filtered[leftIndex].id,),
                                  onDelete: () => ref
                                      .read(notesNotifierProvider.notifier)
                                      .removeNote(filtered[leftIndex].id),
                                )
                                    .animate(delay: (leftIndex * 80).ms)
                                    .fadeIn(
                                      duration: 350.ms,
                                      curve: Curves.easeOut,
                                    )
                                    .slideY(
                                      begin: 0.25,
                                      end: 0,
                                      duration: 350.ms,
                                      curve: Curves.easeOut,
                                    ),
                              ),
                              const SizedBox(width: _kGridSpacing),
                              if (rightIndex < filtered.length)
                                Expanded(
                                  child: NoteCard(
                                    note: filtered[rightIndex],
                                    onTap: () => _navigateToEditor(
                                        noteId: filtered[rightIndex].id,),
                                    onDelete: () => ref
                                        .read(notesNotifierProvider.notifier)
                                        .removeNote(filtered[rightIndex].id),
                                  )
                                      .animate(delay: (rightIndex * 80).ms)
                                      .fadeIn(
                                        duration: 350.ms,
                                        curve: Curves.easeOut,
                                      )
                                      .slideY(
                                        begin: 0.25,
                                        end: 0,
                                        duration: 350.ms,
                                        curve: Curves.easeOut,
                                      ),
                                )
                              else
                                const Expanded(child: SizedBox()),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: (filtered.length / 2).ceil(),
                  ),
                ),
              );
            },
          ),
        ],
      ),

      // ── Bottom Navigation Bar ──────────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomNavIndex,
        onTap: _onNavTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurface.withAlpha(102),
        elevation: 0,
        selectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.8,
        ),
        // Items must be non-const because labels are localized strings
        // resolved at build time from AppLocalizations.
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.insights_outlined),
            activeIcon: const Icon(Icons.insights),
            label: l10n.navInsights,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.folder_outlined),
            activeIcon: const Icon(Icons.folder),
            label: l10n.navFolders,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            activeIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),

      // ── AI Magic FAB ────────────────────────────────────────
      floatingActionButton: AiMagicFab(
        onPressed: () => _navigateToEditor(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  // ── Profile sheet ────────────────────────────────────────────

  void _showProfileSheet(BuildContext context) {
    final settings = ref.read(settingsProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ProfileSheetContent(
        initialColorValue: settings.profileColorValue,
        initialText: settings.profileInitial,
        onColorChanged: (v) =>
            ref.read(settingsProvider.notifier).setProfileColor(v),
        onInitialChanged: (v) =>
            ref.read(settingsProvider.notifier).setProfileInitial(v),
      ),
    );
  }

  // ── Builder helpers ──────────────────────────────────────────

  SliverPadding _buildSkeletonGrid() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, _) => const NoteCardSkeleton(),
          childCount: _kSkeletonCount,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: _kGridAspectRatio,
          crossAxisSpacing: _kGridSpacing,
          mainAxisSpacing: _kGridSpacing,
        ),
      ),
    );
  }

  SliverFillRemaining _buildErrorSliver(Object error) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return SliverFillRemaining(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 56,
                color: colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.couldNotLoadNotes,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withAlpha(153),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
                onPressed: () =>
                    ref.invalidate(notesNotifierProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverFillRemaining _buildEmptySliver(String category) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.note_add_outlined,
              size: 64,
              color: colorScheme.primary.withAlpha(128),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(
                  begin: 0.95,
                  end: 1.05,
                  duration: 1500.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 16),
            Text(
              category == 'All'
                  ? l10n.noNotesYet
                  : l10n.noCategoryNotes(category),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tapToCreate,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withAlpha(153),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Search delegate ───────────────────────────────────────────

/// [SearchDelegate] that filters [Note] objects by title and content
/// and returns the selected note's id to the caller via [close].
class _NoteSearchDelegate extends SearchDelegate<int?> {
  _NoteSearchDelegate({required this.notes, required this.l10n});

  final List<Note> notes;
  final AppLocalizations l10n;

  @override
  String get searchFieldLabel => l10n.searchHint;

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    if (query.isEmpty) {
      return Center(
        child: Text(
          l10n.searchType,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withAlpha(128),
              ),
        ),
      );
    }

    final q = query.toLowerCase();
    final results = notes
        .where(
          (n) =>
              n.title.toLowerCase().contains(q) ||
              n.content.toLowerCase().contains(q),
        )
        .toList();

    if (results.isEmpty) {
      return Center(
        child: Text(
          l10n.searchNoResults(query),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withAlpha(128),
              ),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: results.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        indent: 72,
        color: colorScheme.outlineVariant.withAlpha(60),
      ),
      itemBuilder: (ctx, i) {
        final note = results[i];
        return ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.note_outlined,
              color: colorScheme.onPrimaryContainer,
              size: 20,
            ),
          ),
          title: Text(
            note.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: note.content.trim().isNotEmpty
              ? Text(
                  note.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withAlpha(153),
                    fontSize: 12,
                  ),
                )
              : null,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              note.category,
              style: TextStyle(
                fontSize: 11,
                color: colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          onTap: () => close(ctx, note.id),
        );
      },
    );
  }
}

// ── Profile sheet content ─────────────────────────────────────

/// StatefulWidget that owns the [TextEditingController] lifecycle,
/// preventing the `_dependents.isEmpty` assertion that occurs when
/// the controller is disposed in `whenComplete` while the exit
/// animation still holds a reference to it.
class _ProfileSheetContent extends StatefulWidget {
  const _ProfileSheetContent({
    required this.initialColorValue,
    required this.initialText,
    required this.onColorChanged,
    required this.onInitialChanged,
  });

  final int initialColorValue;
  final String initialText;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<String> onInitialChanged;

  @override
  State<_ProfileSheetContent> createState() => _ProfileSheetContentState();
}

class _ProfileSheetContentState extends State<_ProfileSheetContent> {
  late int _selectedColor;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColorValue;
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Title + live avatar preview
          Row(
            children: [
              Text(
                l10n.profileTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (_, value, __) => CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(_selectedColor),
                  child: Text(
                    value.text.isEmpty ? '?' : value.text,
                    style: TextStyle(
                      fontSize: value.text.length > 1 ? 14 : 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Color section
          Text(
            l10n.profileColorLabel,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 12,
              children: _kProfileColors.map((colorValue) {
                final isSelected = colorValue == _selectedColor;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedColor = colorValue);
                    widget.onColorChanged(colorValue);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(colorValue),
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(
                              color: colorScheme.onSurface,
                              width: 2.5,
                            )
                          : null,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Color(colorValue).withAlpha(100),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          // Initial / emoji section
          Text(
            l10n.profileInitialLabel,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            maxLength: 2,
            decoration: InputDecoration(
              hintText: l10n.profileInitialHint,
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) widget.onInitialChanged(value);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
