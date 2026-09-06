import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/state/app_controller.dart';
import 'repositories/achievement_repository.dart';
import 'repositories/community_repository.dart';
import 'repositories/connection_repository.dart';
import 'repositories/course_repository.dart';
import 'repositories/dream_repository.dart';
import 'repositories/learning_repository.dart';
import 'repositories/mentor_repository.dart';
import 'repositories/portfolio_repository.dart';
import 'repositories/project_repository.dart';
import 'repositories/roadmap_repository.dart';
import 'repositories/skill_progress_repository.dart';
import 'services/education/education_engine.dart';
import 'services/education/education_engine_service.dart';
import 'services/education/local_education_engine.dart';
import 'services/dream_engine/dream_engine.dart';
import 'services/dream_engine/dream_engine_service.dart';
import 'services/dream_engine/local_dream_engine.dart';
import 'services/local_storage_service.dart';
import 'services/portfolio/portfolio_service.dart';
import 'services/skills/local_skill_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final repository = LocalDreamRepository(storage);
  final roadmapRepository = LocalRoadmapRepository(storage);
  final learningRepository = LocalLearningRepository(storage);
  final skillProgressRepository = LocalSkillProgressRepository(storage);
  final projectRepository = LocalProjectRepository(storage);
  final portfolioRepository = LocalPortfolioRepository(storage);
  final achievementRepository = LocalAchievementRepository(storage);
  final mentorRepository = LocalMentorRepository(storage);
  final communityRepository = LocalCommunityRepository(storage);
  final connectionRepository = LocalConnectionRepository(storage);

  // The Dream Engine runs locally for this batch. It is wrapped so a secure
  // backend/AI engine can replace it later without changing the UI.
  final DreamEngine dreamEngine = DreamEngineService(
    next: LocalDreamEngine(),
  );

  // The Education Engine also runs locally, wrapped for the same reason. The
  // local engine is reused by the course repository so courses and learning
  // paths stay in sync.
  final LocalEducationEngine localEducationEngine = LocalEducationEngine();
  final EducationEngine educationEngine = EducationEngineService(
    next: localEducationEngine,
  );
  final courseRepository = LocalCourseRepository(localEducationEngine);

  final controller = AppController(
    repository,
    roadmapRepository: roadmapRepository,
    learningRepository: learningRepository,
    dreamEngine: dreamEngine,
    educationEngine: educationEngine,
    courseRepository: courseRepository,
    skillEngine: LocalSkillEngine(),
    skillProgressRepository: skillProgressRepository,
    projectRepository: projectRepository,
    portfolioRepository: portfolioRepository,
    achievementRepository: achievementRepository,
    portfolioService: PortfolioService(),
    mentorRepository: mentorRepository,
    communityRepository: communityRepository,
    connectionRepository: connectionRepository,
  );
  await controller.load();
  runApp(DreamApp(controller: controller));
}
