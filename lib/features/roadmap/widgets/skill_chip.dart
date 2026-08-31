import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// A small, reusable pill chip displaying a skill name.
class SkillChip extends StatelessWidget {
  const SkillChip({super.key, required this.label, this.importance});

  final String label;

  /// Optional 1–5 importance to visually weight the chip (denser fill = higher).
  final int? importance;

  @override
  Widget build(BuildContext context) {
    final filled = (importance ?? 0).clamp(0, 5);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 14,
            color: AppColors.primary.withValues(alpha: 0.6 + filled * 0.08),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.onBackground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
