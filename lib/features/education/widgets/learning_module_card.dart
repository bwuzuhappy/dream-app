import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/learning_module.dart';

/// A single module in the learning path checklist. Shows completion state and
/// whether it's the current (next) module.
class LearningModuleCard extends StatelessWidget {
  const LearningModuleCard({
    super.key,
    required this.module,
    required this.index,
    this.isCurrent = false,
    this.onTap,
  });

  final LearningModule module;
  final int index;
  final bool isCurrent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final completed = module.isCompleted;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingM,
      ),
      color: isCurrent
          ? AppColors.primary.withValues(alpha: 0.10)
          : AppColors.surface,
      child: Row(
        children: [
          _statusIcon(completed, isCurrent),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'MODULE ${(index + 1).toString().padLeft(2, '0')}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  module.title,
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
                if (module.skill != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.bolt_outlined,
                        color: AppColors.accentBlue,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          module.skill!,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (isCurrent) ...[
                  const SizedBox(height: 4),
                  Text(
                    'NEXT MODULE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: isCurrent ? AppColors.primary : AppColors.textMuted,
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
}
