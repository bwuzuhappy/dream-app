import '../../models/dream.dart';
import '../../models/enums.dart';
import '../../models/roadmap.dart';
import '../../models/skill.dart';

/// Source of skill recommendations for a dream pathway.
///
/// Separates *which* skills matter for a dream (the engine) from how they are
/// stored and tracked (a repository). The engine returns suggestions — it never
/// claims that any skill is universal or that the user has mastered it.
abstract class SkillEngine {
  /// The core skills most relevant to a [DreamCategory], ordered by importance.
  List<Skill> getRequiredSkills(DreamCategory? category);

  /// Skills recommended for a specific dream, combining the category core with
  /// skills surfaced from the user's personalized roadmap steps.
  List<Skill> getRecommendedSkills(Dream dream, Roadmap? roadmap);
}
