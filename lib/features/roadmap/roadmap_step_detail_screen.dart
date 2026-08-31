import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../models/roadmap_step.dart';
import 'widgets/skill_chip.dart';

/// Detail view for a single roadmap step, with "Mark Complete" that unlocks the
/// next step.
class RoadmapStepDetailScreen extends StatelessWidget {
  const RoadmapStepDetailScreen({super.key, required this.step});

  final RoadmapStep step;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final roadmap = controller.roadmap;

    // Resolve the live step from the controller so completion state stays fresh.
    final RoadmapStep live =
        roadmap?.steps.firstWhere((s) => s.id == step.id, orElse: () => step) ??
        step;

    final isCurrent = live.isCurrent;
    final isCompleted = live.isCompleted;
    final index = (roadmap?.steps ?? []).indexWhere((s) => s.id == live.id);

    return Scaffold(
      appBar: AppBar(title: Text('${AppStrings.stepLabel} ${_two(index + 1)}')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingS),
          Row(
            children: [
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Text(
                    'YOUR NEXT STEP',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                )
              else if (isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.check, color: AppColors.success, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'COMPLETED',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            live.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          if (live.estimatedEffort != null) ...[
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                const Icon(
                  Icons.schedule,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Estimated: ${live.estimatedEffort}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          if (live.description != null && live.description!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            _Section(
              title: AppStrings.whyItMatters,
              child: Text(
                live.description!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
          ],
          if (live.skills.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            _Section(
              title: AppStrings.whatToWorkOn,
              child: Wrap(
                spacing: AppConstants.spacingS,
                runSpacing: AppConstants.spacingS,
                children: live.skills
                    .map((s) => SkillChip(label: s))
                    .toList(),
              ),
            ),
          ],
          if (live.resources.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            _Section(
              title: AppStrings.suggestedOutcome,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final resource in live.resources)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Icon(
                              Icons.check_circle_outline,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacingS),
                          Expanded(
                            child: Text(
                              resource,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXXL),
          if (isCompleted)
            OutlinedButton.icon(
              onPressed: () => controller.toggleStep(live),
              icon: const Icon(Icons.undo),
              label: const Text('Undo complete'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.textMuted),
              ),
            )
          else
            AppButton(
              label: AppStrings.markComplete,
              icon: Icons.check,
              type: isCurrent ? AppButtonType.primary : AppButtonType.secondary,
              onPressed: isCurrent ? () => controller.toggleStep(live) : null,
            ),
          if (!isCurrent && !isCompleted) ...[
            const SizedBox(height: AppConstants.spacingM),
            Text(
              'Complete your current step first to unlock this one.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }

  String _two(int n) => n.toString().padLeft(2, '0');
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          child,
        ],
      ),
    );
  }
}
