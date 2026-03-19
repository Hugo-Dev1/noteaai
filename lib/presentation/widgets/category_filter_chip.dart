// Part of: HomeScreen
// ============================================================
// [Presentation Layer] CategoryFilterChip Widget
//
// Pill-shaped filter button for the horizontal category filter row.
// Uses AnimatedContainer for smooth color transitions between states.
//
// Design source: Home - AI Notes → horizontal filter row.
// ============================================================

import 'package:flutter/material.dart';

// ── Layout constants ──────────────────────────────────────────
const Duration _kAnimDuration = Duration(milliseconds: 200);
const double _kHeight = 40.0;
const double _kHorizontalPadding = 20.0;

/// A pill-shaped filter chip for selecting note categories on HomeScreen.
///
/// Selected state: [colorScheme.primary] background, [colorScheme.onPrimary] text.
/// Unselected state: [colorScheme.surfaceContainerHighest], [colorScheme.onSurface].
/// Color transitions animate via [AnimatedContainer] at 200ms ease-out.
class CategoryFilterChip extends StatelessWidget {
  const CategoryFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final backgroundColor = isSelected
        ? colorScheme.primary
        : colorScheme.surfaceContainerHighest;

    final textColor = isSelected
        ? colorScheme.onPrimary
        : colorScheme.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: _kAnimDuration,
        curve: Curves.easeOut,
        height: _kHeight,
        padding: const EdgeInsets.symmetric(horizontal: _kHorizontalPadding),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: _kAnimDuration,
            curve: Curves.easeOut,
            style: Theme.of(context).textTheme.labelLarge!.copyWith(
              color: textColor,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
