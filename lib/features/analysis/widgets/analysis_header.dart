import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/dream.dart';

/// The header shown at the top of an analysis result — the dream title and a
/// one-line summary.
class AnalysisHeader extends StatelessWidget {
  const AnalysisHeader({
    super.key,
    required this.dream,
    required this.summary,
    this.showDemoNotice = false,
  });

  final Dream dream;
  final String summary;
  final bool showDemoNotice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(dream.mood.icon, color: dream.mood.color, size: 22),
              const SizedBox(width: AppConstants.spacingS),
              Text(
                dream.relativeDate,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            dream.title,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingS),
            Text(
              summary,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary, height: 1.4),
            ),
          ],
          if (showDemoNotice) ...[
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                const Icon(
                  Icons.science_outlined,
                  size: 16,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppStrings.demoProviderNotice,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.warning),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
