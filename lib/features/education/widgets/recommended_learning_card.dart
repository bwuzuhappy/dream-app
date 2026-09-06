import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/learning_resource.dart';
import 'education_category_chip.dart';

/// A compact card for a recommended [LearningResource], showing its type, free
/// status and a short description. The Explore behaviour is passed by the
/// screen (shows a placeholder when there is no verified URL).
class RecommendedLearningCard extends StatelessWidget {
  const RecommendedLearningCard({
    super.key,
    required this.resource,
    required this.onTap,
  });

  final LearningResource resource;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spacingL),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Icon(
              _iconFor(resource.type?.label),
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: AppConstants.spacingS,
                  runSpacing: 4,
                  children: [
                    if (resource.type != null)
                      EducationCategoryChip(
                        label: resource.type!.label,
                        outlined: true,
                        color: AppColors.accentBlue,
                      ),
                    if (resource.level != null)
                      EducationCategoryChip(label: resource.level!.label),
                    EducationCategoryChip(
                      label: resource.isFree ? 'Free' : 'Paid',
                      color: resource.isFree ? AppColors.success : AppColors.warning,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  IconData _iconFor(String? type) {
    switch (type) {
      case 'Video':
        return Icons.play_circle_outline;
      case 'Book':
        return Icons.menu_book_outlined;
      case 'Article':
        return Icons.article_outlined;
      case 'Practice':
        return Icons.edit_note;
      case 'Project':
        return Icons.construction_outlined;
      case 'Documentation':
        return Icons.description_outlined;
      default:
        return Icons.school_outlined;
    }
  }
}
