import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/skill_progress.dart';

/// A small pill showing a skill's status with a colour that maps to its stage.
class SkillStatusChip extends StatelessWidget {
  const SkillStatusChip({super.key, required this.status});

  final SkillStatus status;

  Color get _color {
    switch (status) {
      case SkillStatus.notStarted:
        return AppColors.textMuted;
      case SkillStatus.learning:
        return AppColors.accentBlue;
      case SkillStatus.practicing:
        return AppColors.primary;
      case SkillStatus.building:
        return AppColors.warning;
      case SkillStatus.demonstrated:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: _color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: _color),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: _color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
