import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/dream_header.dart';
import '../../core/widgets/opportunity_card.dart';
import '../../core/widgets/section_header.dart';
import '../dream/dream_engine_screen.dart';
import '../roadmap/roadmap_screen.dart';
import '../roadmap/widgets/next_step_card.dart';
import '../roadmap/widgets/roadmap_progress.dart';

/// Home tab: greeting, the user's dream, next step, journey progress and
/// opportunities.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final profile = controller.profile;
    final dream = controller.dream;
    final hasRoadmap = controller.hasRoadmap;
    final currentStep = controller.currentStep;
    final nextAction = controller.getNextAction();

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
              onAction: () => _openRoadmap(context),
            ),
          const SizedBox(height: AppConstants.spacingXL),
          if (hasRoadmap && currentStep != null) ...[
            NextStepCard(
              title: nextAction ?? currentStep.title,
              description:
                  'Complete this step to move forward on your path to '
                  '"${dream?.title}".',
              onAction: () => _openRoadmap(context),
              actionLabel: AppStrings.continueJourney,
            ),
            const SizedBox(height: AppConstants.spacingXL),
          ] else if (!hasRoadmap) ...[
            _ReadyToBuildCard(
              onBuild: () => Navigator.of(context).push(
                appPageRoute(const DreamEngineScreen()),
              ),
            ),
            const SizedBox(height: AppConstants.spacingXL),
          ],
          if (hasRoadmap) ...[
            RoadmapProgress(
              roadmap: controller.roadmap!,
              onOpen: () => _openRoadmap(context),
            ),
          ],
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

  void _openRoadmap(BuildContext context) {
    final controller = AppScope.of(context);
    if (!controller.hasRoadmap) return;
    Navigator.of(context).push(appPageRoute(const RoadmapScreen()));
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

class _ReadyToBuildCard extends StatelessWidget {
  const _ReadyToBuildCard({required this.onBuild});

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
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onBuild,
              icon: const Icon(Icons.rocket_launch),
              label: const Text(AppStrings.buildMyPath),
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 52),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
