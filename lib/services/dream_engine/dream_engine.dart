import '../../models/dream.dart';
import '../../models/education_path.dart';
import '../../models/roadmap.dart';
import '../../models/skill.dart';
import '../../models/user_profile.dart';

/// The result of running the Dream Engine for a dream.
///
/// Carries the generated [roadmap] plus the supporting skills and education
/// pathways so the UI can render a complete, personalized plan.
class DreamPlan {
  DreamPlan({
    required this.roadmap,
    this.skills = const [],
    this.educationPaths = const [],
  });

  final Roadmap roadmap;
  final List<Skill> skills;
  final List<EducationPath> educationPaths;
}

/// The interface the UI depends on for turning a dream into a personalized
/// roadmap.
///
/// The Flutter screens talk to this abstraction — never to concrete engine
/// logic — so a future backend/AI-powered engine can be swapped in without
/// changing the UI.
abstract class DreamEngine {
  /// Generates a personalized [Roadmap] (and supporting skills / education
  /// paths) for the given [dream] and [profile].
  Future<DreamPlan> generateRoadmap(Dream dream, UserProfile? profile);
}
