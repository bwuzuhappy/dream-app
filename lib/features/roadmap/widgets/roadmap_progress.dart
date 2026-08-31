import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../models/roadmap.dart';

/// A compact progress card showing completed/total steps and a rounded percent,
/// with the current step highlighted. Reused on Home and Progress.
class RoadmapProgress extends StatelessWidget {
  const RoadmapProgress({super.key, required this.roadmap, this.onOpen});

  final Roadmap roadmap;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final percent = roadmap.progressPercent.round();
    return AppCard(
      onTap: onOpen,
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
          ProgressBar(progress: roadmap.progressPercent / 100),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            '${roadmap.completedSteps} of ${roadmap.totalSteps} steps completed',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (onOpen != null) ...[
            const SizedBox(height: AppConstants.spacingM),
            TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.route),
              label: const Text(AppStrings.viewRoadmap),
            ),
          ],
        ],
      ),
    );
  }
}
