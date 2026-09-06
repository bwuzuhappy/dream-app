import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import 'learning_module_detail_screen.dart';
import 'learning_path_screen.dart';
import 'widgets/learning_progress_card.dart';
import 'widgets/skill_requirement_card.dart';

/// The My Learning screen: overall learning progress, the current module, and
/// skills in progress. Entry point reached from the Home "My Learning" action.
class LearningProgressScreen extends StatelessWidget {
  const LearningProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final path = controller.learningPath;
    final current = path?.currentModule;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myLearning)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          if (controller.hasLearningPath) ...[
            LearningProgressCard(
              percent: controller.learningProgressPercent,
              completed: controller.learningCompletedModules,
              total: controller.learningTotalModules,
              onOpen: () => Navigator.of(context).push(
                appPageRoute(const LearningPathScreen()),
              ),
            ),
            if (current != null) ...[
              const SizedBox(height: AppConstants.spacingXL),
              SectionHeader(title: AppStrings.currentModule),
              const SizedBox(height: AppConstants.spacingM),
              _CurrentModuleCard(
                title: current.title,
                skill: current.skill,
                onTap: () => Navigator.of(context).push(
                  appPageRoute(
                    LearningModuleDetailScreen(module: current),
                  ),
                ),
              ),
            ],
            if (controller.recommendedSkills.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingXL),
              SectionHeader(title: AppStrings.skillsInProgress),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  const SkillProgressCaption(),
                ],
              ),
              const SizedBox(height: AppConstants.spacingM),
              for (final skill in controller.recommendedSkills)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                  child: SkillRequirementCard(
                    skill: skill,
                    progress: controller.skillLearningProgress(skill),
                  ),
                ),
            ],
          ] else ...[
            AppCard(
              padding: const EdgeInsets.all(AppConstants.spacingXXL),
              child: Column(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.primary,
                    size: 48,
                  ),
                  const SizedBox(height: AppConstants.spacingL),
                  Text(
                    AppStrings.noLearningPathTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppConstants.spacingS),
                  Text(
                    AppStrings.noLearningPathBody,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }
}

class _CurrentModuleCard extends StatelessWidget {
  const _CurrentModuleCard({
    required this.title,
    required this.onTap,
    this.skill,
  });

  final String title;
  final String? skill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: const Icon(Icons.play_circle_outline, color: AppColors.primary),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (skill != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Builds: $skill',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            AppStrings.continueLearning,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
