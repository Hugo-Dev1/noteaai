// Part of: HomeScreen
// ============================================================
// [Presentation Layer] AiMagicFab Widget
//
// Extended FAB centered in the BottomNavigationBar notch area.
// Features a gentle idle pulse animation and icon sparkle via flutter_animate.
//
// Design source: Home - AI Notes → "AI Magic" central FAB button.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Extended FAB labelled "AI Magic" for triggering AI note creation.
///
/// Applies a subtle continuous scale-pulse via [flutter_animate] to draw
/// attention to the primary action without causing distraction.
///
/// [onPressed] should navigate to EditorScreen for a new note.
class AiMagicFab extends StatelessWidget {
  const AiMagicFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: 'Create new note',
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 6,
      child: const Icon(Icons.auto_awesome, size: 28),
    )
        // Idle pulse: gently breathes between 1.0 and 1.05 scale.
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scaleXY(
          begin: 1.0,
          end: 1.05,
          duration: 1200.ms,
          curve: Curves.easeInOut,
        );
  }
}
