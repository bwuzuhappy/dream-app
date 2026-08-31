import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/roadmap.dart';

/// A header for a roadmap showing the dream, progress bar and completion count.
class RoadmapHeader extends StatelessWidget {
  const RoadmapHeader({
    super.key,
    required this.roadmap,
    this.dreamTitle,
  });

  final Roadmap roadmap;
  final String? dreamTitle;

  @override
  Widget build(BuildContext context) {
    final percent = roadmap.progressPercent;
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        gradient: AppColors.heroGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.yourDream.toUpperCase(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            dreamTitle ?? roadmap.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: AppConstants.spacingXL),
          Text(
            AppStrings.overallProgress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: AppConstants.spacingS),
          RoadmapProgressBar(
            progress: percent / 100,
            backgroundColor: Colors.white.withValues(alpha: 0.25),
            trackColor: Colors.white,
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            '${roadmap.completedSteps} of ${roadmap.totalSteps} steps complete '
            '· ${percent.round()}%',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// Progress bar used inside the gradient [RoadmapHeader] (light track).
class RoadmapProgressBar extends StatelessWidget {
  const RoadmapProgressBar({
    super.key,
    required this.progress,
    this.backgroundColor = Colors.white24,
    this.trackColor = Colors.white,
    this.height = 8,
  });

  final double progress;
  final Color? backgroundColor;
  final Color trackColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: trackColor,
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
          ),
        );
      },
    );
  }
}
