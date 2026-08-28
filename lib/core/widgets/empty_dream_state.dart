import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import 'app_button.dart';

/// A distinct empty state shown when the journal has no dreams yet.
class EmptyDreamState extends StatelessWidget {
  const EmptyDreamState({super.key, this.onRecord});

  final VoidCallback? onRecord;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                gradient: AppColors.heroGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.nights_stay_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            Text(
              AppStrings.emptyJournalTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              AppStrings.emptyJournalBody,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacingXL),
            AppButton(
              label: AppStrings.recordFirstDream,
              icon: Icons.add,
              onPressed: onRecord,
              expand: false,
            ),
          ],
        ),
      ),
    );
  }
}
