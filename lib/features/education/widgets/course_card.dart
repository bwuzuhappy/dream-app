import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/course.dart';
import 'education_category_chip.dart';

/// A card presenting a [Course] with its provider, level, free/paid status,
/// description and an explore action.
///
/// If the course has no verified URL the caller (screen) shows a placeholder
/// instead of an invalid link.
class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    required this.onExplore,
  });

  final Course course;
  final VoidCallback onExplore;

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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: const Icon(Icons.menu_book_outlined, color: AppColors.primary),
              ),
              const SizedBox(width: AppConstants.spacingL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (course.provider != null && course.provider!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        course.provider!,
                        style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          Wrap(
            spacing: AppConstants.spacingS,
            runSpacing: AppConstants.spacingS,
            children: [
              if (course.level != null)
                EducationCategoryChip(label: course.level!.label),
              EducationCategoryChip(
                label: course.isFree ? AppStrings.free : AppStrings.paid,
                icon: course.isFree ? Icons.lock_open : Icons.lock_outline,
                color: course.isFree ? AppColors.success : AppColors.warning,
              ),
              if (course.format != null)
                EducationCategoryChip(
                  label: course.format!.label,
                  outlined: true,
                ),
            ],
          ),
          if (course.description != null && course.description!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingM),
            Text(
              course.description!,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingL),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.open_in_new),
              label: const Text(AppStrings.explore),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
