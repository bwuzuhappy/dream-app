import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../models/skill.dart';
import 'skill_status_chip.dart';

/// A tappable card showing a skill's name, progress and status.
class SkillProgressCard extends StatelessWidget {
  const SkillProgressCard({
    super.key,
    required this.skill,
    this.onTap,
  });

  final Skill skill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        child: Ink(
          padding: const EdgeInsets.all(AppConstants.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      skill.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  SkillStatusChip(status: skill.status),
                ],
              ),
              const SizedBox(height: AppConstants.spacingM),
              Row(
                children: [
                  Expanded(
                    child: ProgressBar(progress: skill.progress),
                  ),
                  const SizedBox(width: AppConstants.spacingM),
                  Text(
                    '${skill.progressPercent.round()}%',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
