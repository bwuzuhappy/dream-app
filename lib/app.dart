import 'package:flutter/material.dart';

import 'core/constants/app_strings.dart';
import 'core/state/app_controller.dart';
import 'core/state/app_scope.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/onboarding_flow.dart';
import 'navigation/app_navigation.dart';

/// Root widget of the Dream app.
class DreamApp extends StatelessWidget {
  const DreamApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppStrings.appName,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const _Root(),
      ),
    );
  }
}

/// Chooses between onboarding (first launch) and the main app experience.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return controller.isOnboarded
        ? const AppNavigation()
        : const OnboardingFlow();
  }
}
