import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/skill.dart';
import 'skill_progress_card.dart';

/// Groups a category's skills under a heading, each rendered as a card.
class SkillCategorySection extends StatelessWidget {
  const SkillCategorySection({
    super.key,
    required this.categoryLabel,
    required this.skills,
    this.onSkillTap,
  });

  final String categoryLabel;
  final List<Skill> skills;
  final ValueChanged<Skill>? onSkillTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          categoryLabel,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        for (final skill in skills)
          Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
            child: SkillProgressCard(
              skill: skill,
              onTap: onSkillTap == null ? null : () => onSkillTap!(skill),
            ),
          ),
      ],
    );
  }
}
