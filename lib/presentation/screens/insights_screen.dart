// ============================================================
// [Presentation Layer] AI Insights Dashboard Screen — Phase 5
//
// The "crown jewel" of the NoteAI portfolio.
// Shows AI-generated semantic analytics about the user's notes.
//
// Architecture:
//   InsightsNotifier → GenerateInsightsUseCase → AIOrchestrator
//     → Gemini Pro → InsightsData → fl_chart visualisations
//
// States:
//   loading → skeleton shimmer cards (flutter_animate .shimmer)
//   error   → M3 error card with retry FilledButton
//   data    → full dashboard with staggered card animations
//
// The screen starts with mock data (instant render) and the user
// taps the refresh IconButton to trigger a real Gemini Pro analysis.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noteai/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/entities/insights_data.dart';
import '../providers/ai_provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/ai_highlight_card.dart';
import '../widgets/mood_tracker_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/topic_donut_chart.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  @override
  Widget build(BuildContext context) {
    final insightsAsync = ref.watch(insightsNotifierProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: insightsAsync.when(
        loading: () => _buildLoadingState(colorScheme),
        error: (e, _) => _buildErrorState(e, colorScheme, theme),
        data: (insights) => _buildDashboard(insights, theme, colorScheme),
      ),
    );
  }

  // ── Share ──────────────────────────────────────────────────────

  void _shareInsights(InsightsData insights) {
    final topics = insights.topicDistribution
        .map((t) => '• ${t.label}: ${t.percentage.toInt()}%')
        .join('\n');

    final highlights = insights.highlights
        .map((h) => '${h.isAlert ? '⚠️' : '✅'} ${h.title}: ${h.description}')
        .join('\n\n');

    final text = '''✨ My Notea AI Insights

📊 Mood Score: ${insights.overallMoodScore.toInt()}% (trend: ${insights.moodTrend >= 0 ? '+' : ''}${insights.moodTrend.toInt()})
⚡ Productivity: ${insights.productivityScore.toInt()}%
💡 New Insights: ${insights.newInsightsCount}

📁 Topic Distribution:
$topics

🤖 AI Highlights:
$highlights

Generated with Notea AI powered by Gemini''';

    Share.share(text, subject: 'My NoteAI Insights');
  }

  // ── Dashboard ─────────────────────────────────────────────────

  Widget _buildDashboard(
    InsightsData insights,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final l10n = AppLocalizations.of(context)!;

    // Convert domain MoodPoint list to FlSpot list.
    // Uses array index as x so fl_chart renders evenly-spaced points (0–6).
    final moodSpots = insights.moodHistory
        .asMap()
        .entries
        .map((e) => e.value.toFlSpot(e.key))
        .toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Collapsible App Bar ───────────────────────────────
        SliverAppBar(
          expandedHeight: 120,
          pinned: true,
          backgroundColor: colorScheme.surface,
          surfaceTintColor: colorScheme.surface,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: FilledButton.icon(
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: Text(l10n.analyze, style: const TextStyle(fontSize: 13)),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () =>
                    ref.read(insightsNotifierProvider.notifier).generateInsights(),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: l10n.shareInsightsTooltip,
              onPressed: () => _shareInsights(insights),
            ),
            const SizedBox(width: 4),
          ],
          // Title lives in background so it fades out on collapse
          // and never intrudes into the toolbar row.
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Text(
                  l10n.yourInsights,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),

        // ── Dashboard Content ─────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // ── Budget chip ─────────────────────────────────
              const _BudgetStatusChip()
                  .animate()
                  .fadeIn(delay: 50.ms, duration: 300.ms),

              const SizedBox(height: 16),

              // ── Mood Tracker ─────────────────────────────────
              MoodTrackerCard(
                percentage: insights.overallMoodScore,
                trend: insights.moodTrend,
                dataPoints: moodSpots,
              )
                  .animate(delay: 100.ms)
                  .fadeIn(duration: 400.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.2, end: 0, duration: 400.ms),

              const SizedBox(height: 24),

              // ── Section title: Topic Distribution ─────────────
              _SectionHeader(
                title: l10n.topicDistribution,
                theme: Theme.of(context),
              ).animate(delay: 200.ms).fadeIn(duration: 300.ms),

              const SizedBox(height: 12),

              // ── Donut Chart (domain TopicSlice with colorHex) ──
              TopicDonutChart(slices: insights.topicDistribution)
                  .animate(delay: 250.ms)
                  .fadeIn(duration: 400.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.2, end: 0, duration: 400.ms),

              const SizedBox(height: 16),

              // ── Stat Cards ────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '${insights.newInsightsCount}',
                      label: l10n.newInsightsLabel,
                      icon: Icons.auto_awesome,
                      accentColor: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      value: '${insights.productivityScore.toInt()}%',
                      label: l10n.productivityLabel,
                      icon: Icons.bolt,
                      accentColor: colorScheme.secondary,
                    ),
                  ),
                ],
              )
                  .animate(delay: 300.ms)
                  .fadeIn(duration: 350.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.15, end: 0, duration: 350.ms),

              const SizedBox(height: 24),

              // ── Section title: AI Highlights ──────────────────
              _SectionHeader(
                title: l10n.aiHighlights,
                theme: Theme.of(context),
              ).animate(delay: 380.ms).fadeIn(duration: 300.ms),

              const SizedBox(height: 12),

              // ── AI Highlight cards with stagger ───────────────
              // Each card receives staggerIndex so AiHighlightCard
              // computes its own delay: (400 + index * 80) ms.
              ...insights.highlights.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AiHighlightCard(
                    title: entry.value.title,
                    description: entry.value.description,
                    type: entry.value.isAlert
                        ? AiHighlightType.alert
                        : AiHighlightType.growth,
                    staggerIndex: entry.key,
                  ),
                );
              }),

              const SizedBox(height: 24),

              // ── Section title: Weekly Summary ─────────────────
              _SectionHeader(
                title: l10n.weeklySummary,
                theme: Theme.of(context),
              ).animate(delay: 480.ms).fadeIn(duration: 300.ms),

              const SizedBox(height: 12),

              // ── Weekly Summary card ───────────────────────────
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.summarize_rounded,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          insights.weeklySummary,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate(delay: 520.ms)
                  .fadeIn(duration: 350.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.15, end: 0, duration: 350.ms),

              const SizedBox(height: 24),

              // ── Section title: Goal Tracking ──────────────────
              if (insights.goals.isNotEmpty) ...[
                _SectionHeader(
                  title: l10n.goalTracking,
                  theme: Theme.of(context),
                ).animate(delay: 560.ms).fadeIn(duration: 300.ms),

                const SizedBox(height: 12),

                ...insights.goals.asMap().entries.map((entry) {
                  final i = entry.key;
                  final goal = entry.value;
                  final (statusColor, statusIcon) = switch (goal.status) {
                    'completed' => (
                        Colors.green,
                        Icons.check_circle_rounded
                      ),
                    'at-risk' => (colorScheme.error, Icons.warning_rounded),
                    _ => (colorScheme.primary, Icons.radio_button_checked),
                  };
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      elevation: 0,
                      color: colorScheme.surfaceContainerHighest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(statusIcon, size: 18, color: statusColor),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    goal.goal,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withAlpha(31),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    goal.status,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (goal.evidence.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                goal.evidence,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface.withAlpha(153),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )
                      .animate(delay: Duration(milliseconds: 580 + i * 60))
                      .fadeIn(duration: 300.ms, curve: Curves.easeOut)
                      .slideY(begin: 0.1, end: 0, duration: 300.ms);
                }),

                const SizedBox(height: 24),
              ],

              // ── Section title: Recommendations ────────────────
              if (insights.recommendations.isNotEmpty) ...[
                _SectionHeader(
                  title: l10n.recommendations,
                  theme: Theme.of(context),
                ).animate(delay: 640.ms).fadeIn(duration: 300.ms),

                const SizedBox(height: 12),

                ...insights.recommendations.asMap().entries.map((entry) {
                  final i = entry.key;
                  final rec = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              rec,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(height: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate(delay: Duration(milliseconds: 660 + i * 60))
                      .fadeIn(duration: 300.ms, curve: Curves.easeOut)
                      .slideY(begin: 0.1, end: 0, duration: 300.ms);
                }),

                const SizedBox(height: 24),
              ],

              const SizedBox(height: 8),

              // ── AI attribution footer ─────────────────────────
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 14,
                      color: colorScheme.onSurface.withAlpha(102),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.poweredByGeminiPro,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurface.withAlpha(102),
                      ),
                    ),
                  ],
                ),
              ).animate(delay: 600.ms).fadeIn(duration: 400.ms),

              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }

  // ── Loading state ─────────────────────────────────────────────

  Widget _buildLoadingState(ColorScheme colorScheme) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 120,
          pinned: true,
          backgroundColor: colorScheme.surface,
          surfaceTintColor: colorScheme.surface,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.fromLTRB(20, 0, 0, 16),
            title: Text(
              l10n.yourInsights,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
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
                const SizedBox(height: 28),
                Text(
                  l10n.creatingInsights,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.analyzingNotes,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withAlpha(153),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Error state ───────────────────────────────────────────────

  Widget _buildErrorState(
    Object error,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.couldNotGenerateInsights,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withAlpha(153),
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.tryAgain),
              onPressed: () => ref
                  .read(insightsNotifierProvider.notifier)
                  .generateInsights(),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Private sub-widgets ───────────────────────────────────────

/// Section title with consistent bold styling.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.theme});

  final String title;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// Pill-shaped chip displaying the current month's AI spend.
///
/// Reads [currentMonthSpendProvider] in real-time. Shows a warning
/// colour when spend exceeds [AppConstants.budgetWarningThresholdUsd].
class _BudgetStatusChip extends ConsumerWidget {
  const _BudgetStatusChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spendAsync = ref.watch(currentMonthSpendProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return spendAsync.when(
      // Hide the chip while loading — avoids layout jank on first render.
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (spend) {
        final isWarning = spend >= 8.0;
        final chipColor = isWarning ? colorScheme.error : colorScheme.primary;

        return Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: chipColor.withAlpha(31),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isWarning
                      ? Icons.warning_amber_rounded
                      : Icons.savings_rounded,
                  size: 14,
                  color: chipColor,
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.aiBudgetLabel(spend.toStringAsFixed(3)),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: chipColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
