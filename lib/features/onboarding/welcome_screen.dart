import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_button.dart';

/// First onboarding screen: hero intro and call to action.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onStart,
    required this.onHaveAccount,
  });

  final VoidCallback onStart;
  final ValueChanged<BuildContext> onHaveAccount;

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
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.rocket_launch, color: Colors.white, size: 48),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            Text(
              AppStrings.welcomeHeadline,
              style: textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),
            Text(
              AppStrings.welcomeBody,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const Spacer(flex: 3),
            AppButton(
              label: AppStrings.startMyJourney,
              icon: Icons.arrow_forward,
              onPressed: onStart,
              expand: true,
            ),
            const SizedBox(height: AppConstants.spacingM),
            Center(
              child: TextButton(
                onPressed: () => onHaveAccount(context),
                child: const Text(AppStrings.haveAccount),
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),
          ],
        ),
      ),
    );
  }
}
