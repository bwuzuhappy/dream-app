import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// A small reusable pill chip used for education categories and levels (e.g.
/// "Beginner", "Free", "Technology").
class EducationCategoryChip extends StatelessWidget {
  const EducationCategoryChip({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.primary,
    this.outlined = false,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: outlined
            ? Colors.transparent
            : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.brightness == Brightness.dark
                  ? AppColors.onBackground
                  : color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
