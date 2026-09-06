import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/mentorship_request.dart';

/// A small pill showing a mentorship request's status.
///
/// Status is conveyed with an icon and label as well as color, so it is never
/// communicated through color alone.
class MentorshipStatusChip extends StatelessWidget {
  const MentorshipStatusChip({super.key, required this.status});

  final MentorshipRequestStatus status;

  (IconData, Color) get _visual {
    switch (status) {
      case MentorshipRequestStatus.pending:
        return (Icons.schedule, AppColors.warning);
      case MentorshipRequestStatus.accepted:
        return (Icons.check_circle_outline, AppColors.success);
      case MentorshipRequestStatus.declined:
        return (Icons.cancel_outlined, AppColors.danger);
      case MentorshipRequestStatus.cancelled:
        return (Icons.close, AppColors.textMuted);
      case MentorshipRequestStatus.completed:
        return (Icons.flag_outlined, AppColors.accentBlue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _visual;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
