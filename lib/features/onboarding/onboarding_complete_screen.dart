import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';

/// Final onboarding screen: brief confirmation before entering the app.
class OnboardingCompleteScreen extends StatelessWidget {
  const OnboardingCompleteScreen({super.key, required this.onBuildPath});

  final VoidCallback onBuildPath;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(flex: 2),
            Center(
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
                child: Icon(
                  Icons.auto_awesome,
                  size: 52,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingXXL),
            Text(
              AppStrings.completeTitle,
              style: textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),
            Text(
              AppStrings.completeBody,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(flex: 3),
            AppButton(
              label: AppStrings.buildMyPath,
              icon: Icons.rocket_launch,
              onPressed: onBuildPath,
            ),
            const SizedBox(height: AppConstants.spacingL),
          ],
        ),
      ),
    );
  }
}