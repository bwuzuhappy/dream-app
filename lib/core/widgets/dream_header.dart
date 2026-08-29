import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import 'app_button.dart';

/// A gradient hero header displaying the user's dream with an optional action.
class DreamHeader extends StatelessWidget {
  const DreamHeader({
    super.key,
    required this.dreamTitle,
    this.eyebrow = AppStrings.yourDream,
    this.actionLabel,
    this.onAction,
    this.showCategoryEmoji = false,
    this.categoryEmoji,
  });

  final String dreamTitle;
  final String eyebrow;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showCategoryEmoji;
  final String? categoryEmoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              showCategoryEmoji ? Icons.auto_awesome : Icons.auto_awesome,
              color: Colors.white.withValues(alpha: 0.12),
              size: 140,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$eyebrow  ${categoryEmoji ?? ''}'.trim(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  dreamTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AppConstants.spacingXL),
                  AppButton(
                    label: actionLabel!,
                    icon: Icons.arrow_forward,
                    onPressed: onAction,
                    expand: false,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
