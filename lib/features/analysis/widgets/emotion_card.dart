import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/dream_emotion.dart';

/// Displays a single emotion with its name, qualitative intensity and a short
/// description. Intensity is shown qualitatively (never as a percentage) to
/// avoid implying measurable or diagnostic certainty.
class EmotionCard extends StatelessWidget {
  const EmotionCard({super.key, required this.emotion});

  final DreamEmotion emotion;

  @override
  Widget build(BuildContext context) {
    final color = emotion.color;
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Icon(emotion.icon, color: color, size: 22),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        emotion.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      emotion.intensity.label,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: color, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _IntensityBar(intensity: emotion.intensity, color: color),
                const SizedBox(height: 6),
                Text(
                  emotion.description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntensityBar extends StatelessWidget {
  const _IntensityBar({required this.intensity, required this.color});

  final EmotionIntensity intensity;
  final Color color;

  int get _segments {
    switch (intensity) {
      case EmotionIntensity.subtle:
        return 1;
      case EmotionIntensity.mild:
        return 2;
      case EmotionIntensity.pronounced:
        return 3;
      case EmotionIntensity.strong:
        return 4;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(4, (index) {
        final filled = index < _segments;
        return Expanded(
          child: Container(
            height: 4,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: filled ? color : color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
