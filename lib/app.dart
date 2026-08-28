import 'package:flutter/material.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/dream_scope.dart';
import 'features/analysis/data/analysis_controller.dart';
import 'features/dreams/data/dream_controller.dart';
import 'navigation/app_navigation.dart';

/// Root widget of the Dream App.
class DreamApp extends StatelessWidget {
  const DreamApp({
    super.key,
    required this.dreamController,
    required this.analysisController,
  });

  final DreamController dreamController;
  final AnalysisController analysisController;

  @override
  Widget build(BuildContext context) {
    return DreamScope(
      dreamController: dreamController,
      analysisController: analysisController,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppStrings.appName,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const AppNavigation(),
      ),
    );
  }
}
