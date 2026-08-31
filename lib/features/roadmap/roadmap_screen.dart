import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../models/roadmap.dart';
import '../../models/roadmap_step.dart';
import 'roadmap_step_detail_screen.dart';
import 'widgets/roadmap_header.dart';
import 'widgets/roadmap_step_card.dart';
import 'widgets/skill_chip.dart';

/// The full roadmap page: header, vertical timeline of steps, skills and
/// education pathways. Pass [welcome] to enable the "Done" affordance used when
/// first arriving after building the path.
class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({super.key, this.welcome = false});

  final bool welcome;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final dream = controller.dream;
    final roadmap = controller.roadmap;

    if (roadmap == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.yourDreamPath)),
        body: const Center(child: Text(AppStrings.readyToBuildPath)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.yourDreamPath),
        actions: [
          IconButton(
            tooltip: AppStrings.regeneratePath,
            onPressed: () => _confirmRegenerate(context),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          RoadmapHeader(roadmap: roadmap, dreamTitle: dream?.title),
          if (welcome) ...[
            const SizedBox(height: AppConstants.spacingL),
            _DoneBanner(onClose: () {
              Navigator.of(context).maybePop();
            }),
          ],
          const SizedBox(height: AppConstants.spacingXL),
          Text(
            AppStrings.yourJourneyLabel,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacingM),
          _RoadmapTimeline(
            roadmap: roadmap,
            onStepTap: (step) {
              Navigator.of(context).push(
                appPageRoute(
                  RoadmapStepDetailScreen(step: step),
                ),
              );
            },
          ),
          if (controller.suggestedSkills.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            SectionHeader(title: AppStrings.skillsYoullNeed),
            const SizedBox(height: AppConstants.spacingM),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: controller.suggestedSkills
                  .map(
                    (s) => SkillChip(label: s.name, importance: s.importance),
                  )
                  .toList(),
            ),
          ],
          if (controller.educationPaths.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            SectionHeader(title: AppStrings.educationPathways),
            const SizedBox(height: AppConstants.spacingM),
            for (final path in controller.educationPaths)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: _EducationPathCard(
                  title: path.title,
                  level: path.level,
                  description: path.description,
                ),
              ),
          ],
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }

  Future<void> _confirmRegenerate(BuildContext context) async {
    final controller = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(AppStrings.regenerateTitle),
        content: const Text(AppStrings.regenerateBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.continueJourney),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await controller.regenerateRoadmap();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your pathway has been rebuilt.')),
      );
    }
  }
}

/// Vertical timeline connecting roadmap steps.
class _RoadmapTimeline extends StatelessWidget {
  const _RoadmapTimeline({required this.roadmap, required this.onStepTap});

  final Roadmap roadmap;
  final ValueChanged<RoadmapStep> onStepTap;

  @override
  Widget build(BuildContext context) {
    final steps = roadmap.steps;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          RoadmapStepCard(
            step: steps[i],
            index: i,
            total: steps.length,
            onTap: () => onStepTap(steps[i]),
          ),
          if (i < steps.length - 1)
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: Container(
                width: 2,
                height: AppConstants.spacingXL,
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
            ),
        ],
      ],
    );
  }
}

class _EducationPathCard extends StatelessWidget {
  const _EducationPathCard({
    required this.title,
    this.level,
    this.description,
  });

  final String title;
  final String? level;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: null,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: const Icon(Icons.school_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                if (level != null && level!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    level!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (description != null && description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            AppStrings.exploreCommonPathways,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneBanner extends StatelessWidget {
  const _DoneBanner({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.success.withValues(alpha: 0.10),
      padding: const EdgeInsets.all(AppConstants.spacingL),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Text(
              'Your path is ready. Start with your first step whenever you\'re '
              'ready.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(onPressed: onClose, child: const Text(AppStrings.done)),
        ],
      ),
    );
  }
}
