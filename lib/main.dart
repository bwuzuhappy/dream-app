import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/state/app_controller.dart';
import 'repositories/dream_repository.dart';
import 'repositories/roadmap_repository.dart';
import 'services/dream_engine/dream_engine.dart';
import 'services/dream_engine/dream_engine_service.dart';
import 'services/dream_engine/local_dream_engine.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final repository = LocalDreamRepository(storage);
  final roadmapRepository = LocalRoadmapRepository(storage);

  // The Dream Engine runs locally for this batch. It is wrapped so a secure
  // backend/AI engine can replace it later without changing the UI.
  final DreamEngine dreamEngine = DreamEngineService(
    next: LocalDreamEngine(),
  );

  final controller = AppController(
    repository,
    roadmapRepository: roadmapRepository,
    dreamEngine: dreamEngine,
  );
  await controller.load();
  runApp(DreamApp(controller: controller));
}
