import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/progress_bar.dart';

/// A compact card showing overall learning progress with a progress bar and a
/// "modules completed" summary. Progress is always derived from completed
/// modules — never hardcoded.
class LearningProgressCard extends StatelessWidget {
  const LearningProgressCard({
    super.key,
    required this.percent,
    required this.completed,
    required this.total,
    this.onOpen,
    this.openLabel = AppStrings.learningPath,
  });

  final double percent;
  final int completed;
  final int total;
  final VoidCallback? onOpen;
  final String openLabel;

  @override
  Widget build(BuildContext context) {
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
                AppStrings.learningProgressCard,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '${percent.round()}%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          ProgressBar(progress: percent / 100),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            '$completed of $total modules completed',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (onOpen != null) ...[
            const SizedBox(height: AppConstants.spacingM),
            TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(openLabel),
            ),
          ],
        ],
      ),
    );
  }
}
