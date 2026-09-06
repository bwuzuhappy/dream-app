import '../../models/dream.dart';
import '../../models/learning_path.dart';
import '../../models/roadmap.dart';
import '../../models/user_profile.dart';

/// The interface the UI depends on for turning a user's dream into a
/// personalized [LearningPath].
///
/// The Flutter screens talk to this abstraction — never to concrete engine
/// logic — so a future backend / AI recommendation engine can replace the local
/// implementation without changing the UI.
abstract class EducationEngine {
  /// Generates a personalized [LearningPath] for the given [dream], optional
  /// [roadmap] and [profile].
  Future<LearningPath> generateLearningPath(
    Dream dream,
    Roadmap? roadmap,
    UserProfile? profile,
  );
}
