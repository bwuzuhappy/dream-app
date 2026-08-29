import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// An animated, rounded progress bar.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.progress,
    this.height = 10,
    this.color = AppColors.primary,
    this.backgroundColor,
  });

  /// 0.0 – 1.0 (fraction); values outside are clamped.
  final double progress;
  final double height;
  final Color color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                color: backgroundColor ?? Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(height / 2),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: (constraints.maxWidth).clamp(0, double.infinity) *
                      value,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, AppColors.accentBlue],
                    ),
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
