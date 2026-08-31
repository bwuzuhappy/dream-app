import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../models/dream.dart';
import '../roadmap/roadmap_screen.dart';
import '../roadmap/widgets/skill_chip.dart';
import 'dream_engine_screen.dart';
import 'edit_dream_screen.dart';

/// My Dream tab: the stored ambition in detail, roadmap progress, skills and
/// education pathways.
class MyDreamScreen extends StatelessWidget {
  const MyDreamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final dream = controller.dream;
    final hasRoadmap = controller.hasRoadmap;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          if (dream == null)
            const _EmptyDream()
          else ...[
            _DreamCard(
              dream: dream,
              onEdit: () => _showEditSheet(context),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            if (hasRoadmap) ...[
              _PathSection(
                onOpen: () => Navigator.of(context).push(
                  appPageRoute(const RoadmapScreen()),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXL),
            ] else ...[
              _BuildPathCard(
                onBuild: () => Navigator.of(context).push(
                  appPageRoute(const DreamEngineScreen()),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXL),
            ],
            if (controller.suggestedSkills.isNotEmpty) ...[
              SectionHeader(title: AppStrings.skillsYoullNeed),
              const SizedBox(height: AppConstants.spacingM),
              Wrap(
                spacing: AppConstants.spacingS,
                runSpacing: AppConstants.spacingS,
                children: controller.suggestedSkills
                    .map(
                      (s) => SkillChip(
                        label: s.name,
                        importance: s.importance,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppConstants.spacingXL),
            ],
          ],
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const EditDreamScreen(),
    );
  }
}

class _EmptyDream extends StatelessWidget {
  const _EmptyDream();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.flag_outlined,
              size: 40, color: AppColors.primary),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            AppStrings.noDreamYetTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            AppStrings.noDreamYetBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DreamCard extends StatelessWidget {
  const _DreamCard({required this.dream, required this.onEdit});

  final Dream dream;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${dream.category?.emoji ?? ''}  ${dream.title}'.trim(),
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: onEdit,
                tooltip: AppStrings.editDream,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          if (dream.description != null && dream.description!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingS),
            Text(
              dream.description!,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXL),
          _FactRow(
            icon: Icons.category_outlined,
            label: AppStrings.category,
            value: dream.category?.label ?? AppStrings.notSet,
          ),
          const SizedBox(height: AppConstants.spacingM),
          _FactRow(
            icon: Icons.where_to_vote_outlined,
            label: AppStrings.currentStage,
            value: dream.currentStage?.label ?? AppStrings.notSet,
          ),
          if (dream.challenges.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingM),
            Text(
              AppStrings.mainChallenges,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: dream.challenges
                  .map(
                    (c) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        c.label,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.onBackground,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: AppConstants.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (value.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The "Your Path" section showing roadmap progress and a button into the full
/// roadmap.
class _PathSection extends StatelessWidget {
  const _PathSection({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final roadmap = controller.roadmap;
    if (roadmap == null) return const SizedBox.shrink();

    final percent = roadmap.progressPercent.round();
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.yourPath,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '$percent%',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            '${roadmap.completedSteps} / ${roadmap.totalSteps} complete',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          // Simple linear progress
          LinearProgressIndicator(
            value: roadmap.progressPercent / 100,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: AppConstants.spacingL),
          AppButton(
            label: AppStrings.viewFullRoadmap,
            icon: Icons.route,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

class _BuildPathCard extends StatelessWidget {
  const _BuildPathCard({required this.onBuild});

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
