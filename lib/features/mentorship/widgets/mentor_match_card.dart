import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/mentor_match.dart';
import 'mentor_card.dart';

/// A mentor card combined with its match strength and supported reasons.
///
/// Only the qualitative strength (Strong/Good/Potential) and profile-backed
/// reasons are shown — never the raw numeric score.
class MentorMatchCard extends StatelessWidget {
  const MentorMatchCard({super.key, required this.match, this.onTap});

  final MentorMatch match;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MentorCard(mentor: match.mentor, onTap: onTap),
        const SizedBox(height: AppConstants.spacingXS),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingS),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StrengthLabel(strength: match.strength),
              if (match.reasons.isNotEmpty) ...[
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: Text(
                    match.reasons.join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Qualitative match-strength pill (icon + label, never colour alone).
class _StrengthLabel extends StatelessWidget {
  const _StrengthLabel({required this.strength});

  final MatchStrength strength;

  (IconData, Color) get _visual {
    switch (strength) {
      case MatchStrength.strong:
        return (Icons.bolt, AppColors.success);
      case MatchStrength.good:
        return (Icons.thumb_up_alt_outlined, AppColors.accentBlue);
      case MatchStrength.potential:
        return (Icons.explore_outlined, AppColors.textSecondary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _visual;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            strength.label,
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
