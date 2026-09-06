import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_card.dart';
import '../../models/course.dart';
import 'widgets/education_category_chip.dart';

/// Full detail view for a [Course], including its provider, level, format,
/// free/paid status and description, with an explore action. Because the sample
/// dataset has no verified links yet, Explore shows an honest placeholder.
class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.courseDetails)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingS),
          Text(
            course.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          if (course.provider != null && course.provider!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingS),
            Text(
              course.provider!,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingM),
          Wrap(
            spacing: AppConstants.spacingS,
            runSpacing: AppConstants.spacingS,
            children: [
              if (course.level != null)
                EducationCategoryChip(label: course.level!.label),
              if (course.format != null)
                EducationCategoryChip(
                  label: course.format!.label,
                  outlined: true,
                  color: AppColors.accentBlue,
                ),
              EducationCategoryChip(
                label: course.isFree ? AppStrings.free : AppStrings.paid,
                icon: course.isFree ? Icons.lock_open : Icons.lock_outline,
                color: course.isFree ? AppColors.success : AppColors.warning,
              ),
            ],
          ),
          if (course.skill != null) ...[
            const SizedBox(height: AppConstants.spacingM),
            EducationCategoryChip(
              label: 'Builds: ${course.skill}',
              icon: Icons.bolt_outlined,
            ),
          ],
          if (course.description != null &&
              course.description!.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingXL),
            _Section(
              title: AppStrings.aboutThisCourse,
              child: Text(
                course.description!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingXXL),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.warning),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: Text(
                    course.hasUrl
                        ? AppStrings.courseLinkNote
                        : AppStrings.courseLinkPlaceholder,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingXL),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _showExplore(context),
              icon: const Icon(Icons.open_in_new),
              label: const Text(AppStrings.exploreCourse),
            ),
          ),
          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }

  void _showExplore(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          course.hasUrl
              ? 'Opening ${course.title}…'
              : AppStrings.courseLinkPlaceholder,
        ),
      ),
    );
  }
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
