import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/dream.dart';

/// Time-range filter options.
enum DreamDateFilter { allTime, today, thisWeek, thisMonth }

/// The active set of filters on the Dreams screen.
class DreamFilters {
  const DreamFilters({this.mood, this.date = DreamDateFilter.allTime});

  final DreamMood? mood;
  final DreamDateFilter date;

  bool get isActive => mood != null || date != DreamDateFilter.allTime;

  DreamFilters copyWith({DreamMood? mood, DreamDateFilter? date}) {
    return DreamFilters(mood: mood ?? this.mood, date: date ?? this.date);
  }
}

/// Shows the filter bottom sheet and returns the resulting [DreamFilters],
/// or null if the user dismissed without applying.
Future<DreamFilters?> showDreamFilterSheet(
  BuildContext context,
  DreamFilters current,
) {
  return showModalBottomSheet<DreamFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _FilterSheet(initial: current),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});

  final DreamFilters initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late DreamMood? _mood = widget.initial.mood;
  late DreamDateFilter _date = widget.initial.date;

  void _apply() {
    Navigator.of(context).pop(DreamFilters(mood: _mood, date: _date));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.filter,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingXL),

            Text(
              AppStrings.moodFilter.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.textMuted, letterSpacing: 1.1),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: [
                _FilterChip(
                  label: AppStrings.allMoods,
                  selected: _mood == null,
                  onTap: () => setState(() => _mood = null),
                ),
                for (final mood in DreamMood.values)
                  _FilterChip(
                    label: mood.label,
                    icon: mood.icon,
                    selected: _mood == mood,
                    onTap: () => setState(() => _mood = mood),
                  ),
              ],
            ),

            const SizedBox(height: AppConstants.spacingXL),
            Text(
              AppStrings.dateFilter.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.textMuted, letterSpacing: 1.1),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: [
                _FilterChip(
                  label: AppStrings.allTime,
                  selected: _date == DreamDateFilter.allTime,
                  onTap: () => setState(() => _date = DreamDateFilter.allTime),
                ),
                _FilterChip(
                  label: AppStrings.today,
                  selected: _date == DreamDateFilter.today,
                  onTap: () => setState(() => _date = DreamDateFilter.today),
                ),
                _FilterChip(
                  label: AppStrings.thisWeek,
                  selected: _date == DreamDateFilter.thisWeek,
                  onTap: () => setState(() => _date = DreamDateFilter.thisWeek),
                ),
                _FilterChip(
                  label: AppStrings.thisMonth,
                  selected: _date == DreamDateFilter.thisMonth,
                  onTap: () =>
                      setState(() => _date = DreamDateFilter.thisMonth),
                ),
              ],
            ),

            const SizedBox(height: AppConstants.spacingXXL),
            FilledButton(
              onPressed: _apply,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
              child: const Text(AppStrings.viewAllDreams),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(50),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingM,
            vertical: AppConstants.spacingS,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.2)
                : AppColors.surfaceLighter,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: AppColors.primarySoft),
                const SizedBox(width: 5),
              ],
              Text(
                label,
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
    );
  }
}
