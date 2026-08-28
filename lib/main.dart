import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/analysis/data/analysis_controller.dart';
import 'features/dreams/data/dream_controller.dart';
import 'repositories/analysis_repository.dart';
import 'repositories/dream_repository.dart';
import 'services/ai/ai_service.dart';
import 'services/ai/mock_ai_service.dart';
import 'services/analysis/dream_analysis_service.dart';
import 'services/local_storage_service.dart';

/// Builds the active [AiService].
///
/// This is the single seam where the AI provider is chosen. Currently it
/// returns the local development ["MockAiService"]; a future backend-backed
/// implementation can be swapped in here without touching the UI.
AiService _buildAiService() => const MockAiService();

Future<AppDependencies> _initDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);

  final dreamRepository = LocalDreamRepository(storage);
  final dreamController = DreamController(dreamRepository);
  await dreamController.load();

  final analysisRepository = LocalAnalysisRepository(storage);
  final analysisService = DreamAnalysisService(
    _buildAiService(),
    analysisRepository,
  );
  final analysisController = AnalysisController(
    analysisService: analysisService,
  );
  await analysisController.load();

  return AppDependencies(
    dreamController: dreamController,
    analysisController: analysisController,
  );
}

/// Simple holder for the app's shared controllers.
class AppDependencies {
  AppDependencies({
    required this.dreamController,
    required this.analysisController,
  });

  final DreamController dreamController;
  final AnalysisController analysisController;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final deps = await _initDependencies();
  runApp(
    DreamApp(
      dreamController: deps.dreamController,
      analysisController: deps.analysisController,
    ),
  );
}
