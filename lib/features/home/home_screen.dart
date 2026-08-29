import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/dream_header.dart';
import '../../core/widgets/opportunity_card.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/section_header.dart';

/// Home tab: the user's dream, next step, journey preview and opportunities.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final profile = controller.profile;
    final dream = controller.dream;
    final nextStep = controller.nextStep();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          Text(
            _greeting(profile?.firstName),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacingM),
          if (dream != null)
            DreamHeader(
              dreamTitle: dream.title,
              eyebrow: AppStrings.yourDream,
              actionLabel: AppStrings.viewMyPath,
              onAction: () => onOpenTab(1),
            ),
          const SizedBox(height: AppConstants.spacingXL),
          if (nextStep != null) ...[
            _NextStepCard(nextStep: nextStep, onOpen: () => onOpenTab(1)),
            const SizedBox(height: AppConstants.spacingXL),
          ],
          _JourneyPreviewCard(
            completed: controller.completedMilestones,
            total: controller.totalMilestones,
            onOpen: () => onOpenTab(3),
          ),
          if (controller.opportunities.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            SectionHeader(
              title: AppStrings.opportunitiesForYou,
              actionText: AppStrings.seeAll,
              onAction: () => onOpenTab(2),
            ),
            const SizedBox(height: AppConstants.spacingM),
            for (final opportunity in controller.opportunities.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: OpportunityCard(
                  opportunity: opportunity,
                  onTap: () => onOpenTab(2),
                ),
              ),
          ],
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }

  String _greeting(String? firstName) {
    final hour = DateTime.now().hour;
    final base = hour < 12
        ? AppStrings.greetingMorning
        : hour < 18
            ? AppStrings.greetingAfternoon
            : AppStrings.greetingEvening;
    final name = (firstName?.isNotEmpty ?? false) ? firstName! : 'there';
    return '$base${AppStrings.greetingPrefix} $name';
  }
}

class _NextStepCard extends StatelessWidget {
  const _NextStepCard({required this.nextStep, required this.onOpen});

  final ({String title, String reason, String action}) nextStep;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.touch_app_outlined,
                    color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Text(
                AppStrings.yourNextStep,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            nextStep.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.onBackground,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            nextStep.reason,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          TextButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.arrow_forward),
            label: Text(nextStep.action),
          ),
        ],
      ),
    );
  }
}

class _JourneyPreviewCard extends StatelessWidget {
  const _JourneyPreviewCard({
    required this.completed,
    required this.total,
    required this.onOpen,
  });

  final int completed;
  final int total;
  final VoidCallback onOpen;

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
                AppStrings.yourJourney,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingM,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  '$completed/$total',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          ProgressBar(
            progress: total == 0 ? 0 : completed / total,
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            total == 0
                ? AppStrings.journeyStartsHere
                : '$completed ${AppStrings.milestonesComplete}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          TextButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.route),
            label: const Text(AppStrings.viewRoadmap),
          ),
        ],
      ),
    );
  }
}