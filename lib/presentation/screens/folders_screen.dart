// ============================================================
// [Presentation Layer] Folders Screen — Insights History
//
// Displays a chronological history of every AI analysis the user
// has generated. Each card shows the date, mood score, productivity
// score, top topics, and a preview of the highlights.
//
// Tapping a card navigates to InsightsScreen with that snapshot.
// Architecture: ConsumerWidget → insightsHistoryProvider (StateNotifier)
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noteai/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/insights_data.dart';
import '../providers/ai_provider.dart';

class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = ref.watch(insightsHistoryProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App Bar ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 110,
            pinned: true,
            backgroundColor: colorScheme.surface,
            surfaceTintColor: colorScheme.surface,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 0, 16),
              title: Text(
                l10n.insightsHistoryTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),

          // ── Content ─────────────────────────────────────────
          historyAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, __) => SliverFillRemaining(
              child: Center(
                child: Text(
                  l10n.couldNotLoadHistory,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
            data: (history) {
              if (history.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(context, colorScheme, theme, ref),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _SnapshotCard(
                      snapshot: history[index],
                      index: index,
                    ).animate(delay: (index * 60).ms)
                        .fadeIn(duration: 350.ms)
                        .slideY(begin: 0.15, end: 0, duration: 350.ms),
                    childCount: history.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    ColorScheme colorScheme,
    ThemeData theme,
    WidgetRef ref,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            size: 64,
            color: colorScheme.primary.withAlpha(153),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.noAnalysesYet,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.noAnalysesDesc,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withAlpha(153),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            icon: const Icon(Icons.insights_outlined, size: 18),
            label: Text(l10n.goToInsights),
            onPressed: () => context.push('/insights'),
          ),
        ],
      ),
    );
  }
}

// ── Snapshot Card ─────────────────────────────────────────────

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({required this.snapshot, required this.index});

  final InsightsSnapshot snapshot;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final data = snapshot.data;

    // Format date: "Mar 17, 2026 · 5:32 PM"
    final dateStr = DateFormat('MMM d, yyyy · h:mm a').format(snapshot.generatedAt);

    final moodEmoji = data.overallMoodScore >= 75
        ? '😊'
        : data.overallMoodScore >= 50
            ? '😐'
            : '😔';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outline.withAlpha(40)),
      ),
      color: colorScheme.surfaceContainerHighest,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/insights'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header row ──────────────────────────────────
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      size: 18,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.analysisNumber(index + 1),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          dateStr,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurface.withAlpha(128),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.onSurface.withAlpha(102),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ── Stats row ────────────────────────────────────
              Row(
                children: [
                  _StatBadge(
                    label: '$moodEmoji ${data.overallMoodScore.toInt()}%',
                    sublabel: l10n.moodLabel,
                    color: colorScheme.tertiary,
                  ),
                  const SizedBox(width: 8),
                  _StatBadge(
                    label: '⚡ ${data.productivityScore.toInt()}%',
                    sublabel: l10n.productivityLabel,
                    color: colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  _StatBadge(
                    label: '✨ ${data.newInsightsCount}',
                    sublabel: l10n.insightsLabel,
                    color: colorScheme.primary,
                  ),
                ],
              ),

              // ── Top topics ───────────────────────────────────
              if (data.topicDistribution.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: data.topicDistribution.take(3).map((t) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colorScheme.outline.withAlpha(60),
                        ),
                      ),
                      child: Text(
                        '${t.label} ${t.percentage.toInt()}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              // ── First highlight preview ───────────────────────
              if (data.highlights.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        data.highlights.first.isAlert
                            ? Icons.warning_amber_rounded
                            : Icons.trending_up_rounded,
                        size: 14,
                        color: data.highlights.first.isAlert
                            ? colorScheme.error
                            : colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          data.highlights.first.title,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat Badge ────────────────────────────────────────────────

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.label,
    required this.sublabel,
    required this.color,
  });

  final String label;
  final String sublabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              sublabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color.withAlpha(180),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
