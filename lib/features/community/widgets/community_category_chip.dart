import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/community.dart';

/// A small chip showing a community's category.
///
/// Category is shown with an icon and label so it is never communicated by
/// color alone.
class CommunityCategoryChip extends StatelessWidget {
  const CommunityCategoryChip({super.key, required this.category});

  final String? category;

  @override
  Widget build(BuildContext context) {
    final type = CommunityType.fromLabel(category);
    final label = type?.label ?? category ?? 'Community';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentBlue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.people_outline, size: 13, color: AppColors.accentBlue),
          const SizedBox(width: AppConstants.spacingXS),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.accentBlue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
