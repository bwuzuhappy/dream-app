import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/section_header.dart';
import '../dream/dream_engine_screen.dart';
import '../roadmap/roadmap_step_detail_screen.dart';
import '../roadmap/widgets/skill_chip.dart';

/// Progress tab: overall progress, current step, completed and upcoming steps,
/// plus guidance for challenges.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final hasRoadmap = controller.hasRoadmap;
    final completed = controller.completedStepsList;
    final upcoming = controller.upcomingStepsList;
    final current = controller.currentStep;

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
          if (!hasRoadmap)
            _NoRoadmapCard(
              onBuild: () => Navigator.of(context).push(
                appPageRoute(const DreamEngineScreen()),
              ),
            )
          else ...[
            _OverallCard(
              percent: controller.progressPercent.round(),
              completed: controller.completedSteps,
              total: controller.totalSteps,
              fraction: controller.progressPercent / 100,
            ),
            const SizedBox(height: AppConstants.spacingXL),
            if (current != null) ...[
              _CurrentStepCard(stepTitle: current.title),
              const SizedBox(height: AppConstants.spacingXL),
            ],
            SectionHeader(
              title: AppStrings.completed,
              actionText: '${controller.completedSteps}',
            ),
            const SizedBox(height: AppConstants.spacingM),
            if (completed.isEmpty)
              _EmptyRow(text: AppStrings.progressEmptyBody)
            else
              for (final step in completed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                  child: _StepListTile(
                    title: step.title,
                    completed: true,
                  ),
                ),
            const SizedBox(height: AppConstants.spacingXL),
            SectionHeader(
              title: AppStrings.upcoming,
              actionText: '${controller.upcomingStepsList.length}',
            ),
            const SizedBox(height: AppConstants.spacingM),
            if (upcoming.isEmpty)
              _EmptyRow(text: AppStrings.allDone)
            else
              for (final step in upcoming)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                  child: _StepListTile(
                    title: step.title,
                    completed: false,
                    current: step.isCurrent,
                    onTap: () => Navigator.of(context).push(
                      appPageRoute(RoadmapStepDetailScreen(step: step)),
                    ),
                  ),
                ),
            if (controller.suggestedSkills.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingXL),
              SectionHeader(title: AppStrings.skillsToBuild),
              const SizedBox(height: AppConstants.spacingM),
              Wrap(
                spacing: AppConstants.spacingS,
                runSpacing: AppConstants.spacingS,
                children: controller.suggestedSkills
                    .map((s) => SkillChip(label: s.name, importance: s.importance))
                    .toList(),
              ),
            ],
          ],
          const SizedBox(height: AppConstants.spacingXL),
          AppCard(
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            child: Text(
              AppStrings.possiblePathwayNote,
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

class _NoRoadmapCard extends StatelessWidget {
  const _NoRoadmapCard({required this.onBuild});

  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.readyToBuildPath,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            AppStrings.noRoadmapBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          AppButton(
            label: AppStrings.buildMyPath,
            icon: Icons.rocket_launch,
            onPressed: onBuild,
          ),
        ],
      ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({
    required this.percent,
    required this.completed,
    required this.total,
    required this.fraction,
  });

  final int percent;
  final int completed;
  final int total;
  final double fraction;

  @override
  Widget build(BuildContext context) {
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
          ProgressBar(progress: fraction),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            '$completed of $total steps completed',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentStepCard extends StatelessWidget {
  const _CurrentStepCard({required this.stepTitle});

  final String stepTitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      color: AppColors.primary.withValues(alpha: 0.10),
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
                  AppStrings.yourNextStep,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  stepTitle,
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

class _StepListTile extends StatelessWidget {
  const _StepListTile({
    required this.title,
    required this.completed,
    this.current = false,
    this.onTap,
  });

  final String title;
  final bool completed;
  final bool current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingL,
            vertical: AppConstants.spacingM,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              Icon(
                completed
                    ? Icons.check_circle
                    : (current
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked),
                color: completed
                    ? AppColors.success
                    : (current ? AppColors.primary : AppColors.textMuted),
                size: 22,
              ),
              const SizedBox(width: AppConstants.spacingL),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: completed ? AppColors.textMuted : null,
                    decoration: completed ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.textMuted,
                  ),
                ),
              ),
              if (current)
                const Icon(Icons.chevron_right,
                    color: AppColors.primary, size: 20)
              else if (!completed)
                Icon(Icons.chevron_right, color: AppColors.textMuted,
                    size: 20),
            ],
          ),
        ),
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
