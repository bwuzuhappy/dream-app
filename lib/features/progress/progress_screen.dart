import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/goal_card.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/section_header.dart';

/// Progress tab: overall progress, the current milestone and the roadmap.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final completed = controller.completedGoals;
    final upcoming = controller.upcomingGoals;
    final current = controller.currentMilestone;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          Text(
            AppStrings.myProgress,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          _OverallCard(controller: controller),
          const SizedBox(height: AppConstants.spacingXL),
          if (current != null) ...[
            _CurrentMilestoneCard(milestone: current.title),
            const SizedBox(height: AppConstants.spacingXL),
          ],
          SectionHeader(
            title: AppStrings.completed,
            actionText: '${controller.completedMilestones}',
          ),
          const SizedBox(height: AppConstants.spacingM),
          if (completed.isEmpty)
            _EmptyRow(text: AppStrings.progressEmptyBody)
          else
            for (final goal in completed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: GoalCard(
                  goal: goal,
                  onToggle: () => controller.toggleGoal(goal),
                ),
              ),
          const SizedBox(height: AppConstants.spacingXL),
          SectionHeader(
            title: AppStrings.upcoming,
            actionText: '${controller.upcomingGoals.length}',
          ),
          const SizedBox(height: AppConstants.spacingM),
          if (upcoming.isEmpty)
            _EmptyRow(text: AppStrings.allDone)
          else
            for (final goal in upcoming)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: GoalCard(
                  goal: goal,
                  onToggle: () => controller.toggleGoal(goal),
                ),
              ),
          const SizedBox(height: AppConstants.spacingL),
          AppCard(
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            child: Text(
              AppStrings.guidanceMessage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final percent = controller.progressPercent.round();

    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.overallProgress,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '$percent%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          ProgressBar(progress: controller.progressPercent / 100),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            '${controller.completedMilestones} of ${controller.totalMilestones} '
            '${AppStrings.milestonesComplete}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentMilestoneCard extends StatelessWidget {
  const _CurrentMilestoneCard({required this.milestone});

  final String milestone;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.16),
            ),
            child: const Icon(Icons.flag, color: AppColors.primary),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.currentMilestone,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  milestone,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingL),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}