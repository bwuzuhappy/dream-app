import 'package:flutter/material.dart';

import '../../models/dream.dart';
import '../../core/constants/app_colors.dart';
import '../constants/app_constants.dart';

/// A flow/selectable mood selector. Only one mood can be selected.
///
/// Built entirely from the shared [DreamMood] configuration.
class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final DreamMood? selected;
  final ValueChanged<DreamMood> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppConstants.spacingS,
      runSpacing: AppConstants.spacingS,
      children: [
        for (final mood in DreamMood.values)
          _MoodChip(
            mood: mood,
            selected: mood == selected,
            onTap: () => onSelected(mood),
          ),
      ],
    );
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  final DreamMood mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: mood.label,
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(50),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingM,
              vertical: AppConstants.spacingS,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? mood.color.withValues(alpha: 0.2)
                  : AppColors.surfaceLighter,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: selected
                    ? mood.color
                    : Colors.white.withValues(alpha: 0.06),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  mood.icon,
                  size: 18,
                  color: selected ? mood.color : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  mood.label,
                  style: TextStyle(
                    color: selected
                        ? AppColors.onBackground
                        : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
