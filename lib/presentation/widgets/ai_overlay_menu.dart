// Part of: EditorScreen
// ============================================================
// [Presentation Layer] AiOverlayMenu Widget
//
// Glassmorphic dropdown menu that appears when the user taps the AI
// sparkle button in the EditorScreen app bar.
//
// Design source: Note Editor → glassmorphic AI overlay panel.
// ============================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:noteai/l10n/app_localizations.dart';

// ── Layout constants ──────────────────────────────────────────
const double _kMenuWidth = 260.0;
const double _kBorderRadius = 20.0;
const double _kOptionBorderRadius = 12.0;

/// Glassmorphic AI action menu overlaid on the EditorScreen.
///
/// Displays seven AI actions: Summarize, Extract Tasks, Change Tone,
/// Expand Idea, Fix Grammar, Translate, Format Text.
/// Uses [BackdropFilter] for the blur effect and an animated entry
/// (slide up from below + fade in via flutter_animate).
///
/// [isVisible] controls mounting — the parent is responsible for toggling.
/// All action callbacks are optional; unimplemented actions are no-ops.
class AiOverlayMenu extends StatelessWidget {
  const AiOverlayMenu({
    super.key,
    required this.isVisible,
    this.onSummarize,
    this.onExtractTasks,
    this.onChangeTone,
    this.onExpand,
    this.onFixGrammar,
    this.onTranslate,
    this.onFormatText,
    this.onClose,
  });

  final bool isVisible;
  final VoidCallback? onSummarize;
  final VoidCallback? onExtractTasks;
  final VoidCallback? onChangeTone;
  final VoidCallback? onExpand;
  final VoidCallback? onFixGrammar;
  final VoidCallback? onTranslate;
  final VoidCallback? onFormatText;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // ── Scrim: dim + blur the background ─────────────────
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: ColoredBox(
                color: colorScheme.scrim.withAlpha(30),
              ),
            ),
          ),
        ),

        // ── Menu panel ────────────────────────────────────────
        Positioned(
          top: 60,
          right: 12,
          child: _GlassPanel(
            isDark: isDark,
            colorScheme: colorScheme,
            header: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.aiAssistant,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: colorScheme.primary,
                    ),
                  ),
                  GestureDetector(
                    onTap: onClose,
                    child: Icon(
                      Icons.close,
                      size: 18,
                      color: colorScheme.onSurface.withAlpha(153),
                    ),
                  ),
                ],
              ),
            ),
            footer: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Text(
                  l10n.poweredByGemini,
                  style: TextStyle(
                    fontSize: 10,
                    color: colorScheme.onSurface.withAlpha(102),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            options: [
              _AiMenuOption(icon: Icons.short_text,             label: l10n.summarize,    colorScheme: colorScheme, onTap: onSummarize),
              _AiMenuOption(icon: Icons.checklist_rounded,      label: l10n.extractTasks, colorScheme: colorScheme, onTap: onExtractTasks),
              _AiMenuOption(icon: Icons.palette_outlined,       label: l10n.changeTone,   colorScheme: colorScheme, onTap: onChangeTone),
              _AiMenuOption(icon: Icons.open_in_full_rounded,   label: l10n.expandIdea,   colorScheme: colorScheme, onTap: onExpand),
              _AiMenuOption(icon: Icons.spellcheck_rounded,     label: l10n.fixGrammar,   colorScheme: colorScheme, onTap: onFixGrammar),
              _AiMenuOption(icon: Icons.translate_rounded,      label: l10n.translate,    colorScheme: colorScheme, onTap: onTranslate),
              _AiMenuOption(icon: Icons.auto_fix_high_rounded,  label: l10n.formatText,   colorScheme: colorScheme, onTap: onFormatText),
            ],
          )
            .animate()
            .slideY(begin: -0.15, end: 0, duration: 280.ms, curve: Curves.easeOut)
            .fadeIn(duration: 200.ms),
        ),
      ],
    );
  }
}

// ── Private sub-widgets ───────────────────────────────────────

/// The glass-effect container that wraps the menu content.
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.isDark,
    required this.colorScheme,
    required this.header,
    required this.footer,
    required this.options,
  });

  final bool isDark;
  final ColorScheme colorScheme;
  final Widget header;
  final Widget footer;
  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    // Max height: leave room for AppBar (60) + bottom nav (80) + padding
    final maxOptionsHeight = screenHeight - 60 - 80 - 120.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(_kBorderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: _kMenuWidth,
          decoration: BoxDecoration(
            color: isDark
                ? colorScheme.surface.withAlpha(204)
                : colorScheme.surface.withAlpha(230),
            borderRadius: BorderRadius.circular(_kBorderRadius),
            border: Border.all(color: colorScheme.outline.withAlpha(38)),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withAlpha(51),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Divider(height: 1, color: colorScheme.outline.withAlpha(51)),
              // Scrollable if there are many options
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxOptionsHeight),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: options,
                  ),
                ),
              ),
              Divider(height: 1, color: colorScheme.outline.withAlpha(51)),
              footer,
            ],
          ),
        ),
      ),
    );
  }
}

/// A single tappable option row inside the [AiOverlayMenu].
class _AiMenuOption extends StatelessWidget {
  const _AiMenuOption({
    required this.icon,
    required this.label,
    required this.colorScheme,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final ColorScheme colorScheme;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_kOptionBorderRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colorScheme.primary),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
