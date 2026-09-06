import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../models/skill.dart';
import 'skill_detail_screen.dart';
import 'widgets/skill_category_section.dart';
import 'widgets/skill_progress_card.dart';

/// The My Skills tab content: the user's tracked skills and their journey with
/// each one. Deliberately distinguishes learning from demonstrated.
class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final allSkills = controller.skills;
    final started = controller.startedSkills;
    final notStarted = allSkills.where((s) => !s.isStarted).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          Text(
            AppStrings.mySkillsTitle,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            AppStrings.skillsSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          _LearningNote(),
          const SizedBox(height: AppConstants.spacingXL),
          if (allSkills.isEmpty)
            _EmptyState()
          else ...[
            if (started.isNotEmpty) ...[
              SectionTitle(AppStrings.skillsProgressTitle),
              const SizedBox(height: AppConstants.spacingM),
              for (final skill in started)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                  child: SkillProgressCard(
                    skill: skill,
                    onTap: () => _openDetail(context, skill),
                  ),
                ),
              const SizedBox(height: AppConstants.spacingXL),
            ],
            if (notStarted.isNotEmpty) ...[
              SectionTitle(AppStrings.skillsToBuild),
              const SizedBox(height: AppConstants.spacingM),
              _GroupedSkills(skills: notStarted, onSkillTap: (s) => _openDetail(context, s)),
            ],
            const SizedBox(height: AppConstants.spacingXL),
          ],
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, Skill skill) {
    Navigator.of(context).push(
      appPageRoute(SkillDetailScreen(skillId: skill.id)),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }
}

/// Note explaining that learning is distinct from mastery.
class _LearningNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.warning.withValues(alpha: 0.08),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.warning),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Text(
              AppStrings.skillsLearningOnlyNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Groups not-started skills by their category.
class _GroupedSkills extends StatelessWidget {
  const _GroupedSkills({required this.skills, required this.onSkillTap});

  final List<Skill> skills;
  final ValueChanged<Skill> onSkillTap;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Skill>>{};
    for (final skill in skills) {
      final key = skill.category?.label ?? 'Other';
      groups.putIfAbsent(key, () => []).add(skill);
    }
    return Column(
      children: [
        for (final entry in groups.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.spacingXL),
            child: SkillCategorySection(
              categoryLabel: entry.key,
              skills: entry.value,
              onSkillTap: onSkillTap,
            ),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: AppColors.primary,
            size: 32,
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            'Set your dream to see the skills to build.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            'Head to My Dream and build your path — skills will be suggested '
            'from there.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
