import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/roadmap_step.dart';

/// A single step in a vertical roadmap timeline. Shows completion state and
/// whether this is the current (next) step, with a large tap target for
/// accessibility.
class RoadmapStepCard extends StatelessWidget {
  const RoadmapStepCard({
    super.key,
    required this.step,
    required this.index,
    this.onTap,
    this.total = 1,
  });

  final RoadmapStep step;
  final int index;

  /// The 1-based display number (e.g. 1, 2, 3…).
  final int total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final completed = step.isCompleted;
    final current = step.isCurrent;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingM,
      ),
      color: current
          ? AppColors.primary.withValues(alpha: 0.10)
          : AppColors.surface,
      child: Row(
        children: [
          _statusIcon(completed, current),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _two(index + 1),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingS),
                    if (step.category != null)
                      Text(
                        step.category!.label.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                          letterSpacing: 0.6,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  step.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: completed ? AppColors.textMuted : null,
                    decoration:
                        completed ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.textMuted,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (current) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.touch_app_outlined,
                        color: AppColors.primary,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'YOUR NEXT STEP',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: current ? AppColors.primary : AppColors.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _statusIcon(bool completed, bool current) {
    final Color color;
    final IconData icon;
    if (completed) {
      color = AppColors.success;
      icon = Icons.check_circle;
    } else if (current) {
      color = AppColors.primary;
      icon = Icons.radio_button_checked;
    } else {
      color = AppColors.textMuted;
      icon = Icons.radio_button_unchecked;
    }
    return Icon(icon, color: color, size: 26);
  }

  String _two(int n) => n.toString().padLeft(2, '0');
}
