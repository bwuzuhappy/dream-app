import '../../models/dream.dart';
import '../../models/learning_path.dart';
import '../../models/roadmap.dart';
import '../../models/user_profile.dart';
import 'education_engine.dart';

/// An [EducationEngine] implementation that will eventually talk to a secure
/// backend hosting an AI / recommendation Education Engine.
///
/// For now this is a placeholder: constructing it signals the intent, while the
/// actual generation is still performed by [LocalEducationEngine]. AI API keys
/// must NEVER live in the mobile application.
class EducationEngineService implements EducationEngine {
  EducationEngineService({required this.next});

  final EducationEngine next;

  @override
  Future<LearningPath> generateLearningPath(
    Dream dream,
    Roadmap? roadmap,
    UserProfile? profile,
  ) {
    return next.generateLearningPath(dream, roadmap, profile);
  }
}
