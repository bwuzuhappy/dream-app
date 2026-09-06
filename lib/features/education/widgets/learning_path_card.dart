import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/learning_path.dart';

/// A highlighted card presenting the user's learning path with its progress.
class LearningPathCard extends StatelessWidget {
  const LearningPathCard({super.key, required this.path, this.onTap});

  final LearningPath path;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final percent = path.progressPercent;
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusL)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR LEARNING PATH',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  path.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                if (path.description != null && path.description!.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spacingS),
                  Text(
                    path.description!,
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${path.completedModules} / ${path.totalModules} modules',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      '${percent.round()}%',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingM),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(height: AppConstants.spacingM),
                  TextButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('View Learning Path'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
