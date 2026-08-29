import 'package:flutter/material.dart';

import '../../models/goal.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import 'app_card.dart';

/// A roadmap milestone card with completion state.
class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.goal,
    this.onToggle,
    this.showCategory = true,
  });

  final Goal goal;
  final VoidCallback? onToggle;
  final bool showCategory;

  @override
  Widget build(BuildContext context) {
    final completed = goal.isCompleted;

    return AppCard(
      onTap: onToggle,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingM,
      ),
      child: Row(
        children: [
          _statusIcon(completed),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: completed ? AppColors.textMuted : null,
                    decoration: completed ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.textMuted,
                  ),
                ),
                if (showCategory && goal.category != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        goal.category!.icon,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        goal.category!.label,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (onToggle != null)
            Icon(
              completed ? Icons.check_circle : Icons.radio_button_unchecked,
              color: completed ? AppColors.success : AppColors.textMuted,
              size: 24,
            ),
        ],
      ),
    );
  }

  Widget _statusIcon(bool completed) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed
            ? AppColors.success.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.06),
        border: completed ? null : Border.all(color: AppColors.textMuted),
      ),
      child: Icon(
        completed ? Icons.check : Icons.lock_open,
        size: 16,
        color: completed ? AppColors.success : AppColors.textMuted,
      ),
    );
  }
}
