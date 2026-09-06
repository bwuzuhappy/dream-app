import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/progress_bar.dart';

/// A skill with its learning-progress bar.
///
/// The bar represents LEARNING PROGRESS (0–100%) derived from completed
/// modules that target the skill. It is explicitly labelled as learning
/// progress — never a claim about the user's actual proficiency.
class SkillRequirementCard extends StatelessWidget {
  const SkillRequirementCard({
    super.key,
    required this.skill,
    required this.progress,
  });

  final String skill;

  /// 0.0 – 1.0 learning progress for this skill.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final pct = (progress.clamp(0.0, 1.0) * 100).round();
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skill,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingM),
                ProgressBar(
                  progress: progress,
                  height: 6,
                  color: AppColors.primary.withValues(alpha: 0.8),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Text(
            '$pct%',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small helper widget showing the caption that clarifies what skill bars
/// represent.
class SkillProgressCaption extends StatelessWidget {
  const SkillProgressCaption({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      AppStrings.skillProgressLabel,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.textSecondary,
      ),
    );
  }
}
