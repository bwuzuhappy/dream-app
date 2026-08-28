import 'package:flutter/material.dart';

import '../../models/dream.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import 'dream_tag_chip.dart';

/// A reusable card that displays a summary of a [Dream]: title, date, mood,
/// a short preview and tags.
class DreamCard extends StatelessWidget {
  const DreamCard({
    super.key,
    required this.dream,
    this.onTap,
    this.analyzed = false,
  });

  final Dream dream;
  final VoidCallback? onTap;

  /// Whether this dream has a saved analysis (shows a subtle indicator).
  final bool analyzed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : Colors.black.withValues(alpha: 0.05),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _moodBadge(),
              const SizedBox(width: AppConstants.spacingL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dream.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (analyzed) ...[
                          const SizedBox(width: 8),
                          const _AnalyzedBadge(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          dream.mood.icon,
                          size: 15,
                          color: dream.mood.color,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${dream.relativeDate} · ${dream.mood.label}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    if (dream.description.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.spacingS),
                      Text(
                        dream.preview,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (dream.tags.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.spacingS),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final tag in dream.tags)
                            DreamTagChip(label: tag),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spacingS),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moodBadge() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: dream.mood.color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Icon(dream.mood.icon, color: dream.mood.color, size: 24),
    );
  }
}

class _AnalyzedBadge extends StatelessWidget {
  const _AnalyzedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(50),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 11, color: AppColors.primary),
          SizedBox(width: 4),
          Text(
            AppStrings.analyzedBadge,
            style: TextStyle(
              color: AppColors.primarySoft,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
