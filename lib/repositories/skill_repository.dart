import '../models/skill.dart';

/// Abstraction over the source of skill suggestions for a pathway.
///
/// Skills are generated alongside a roadmap by the Dream Engine. This interface
/// keeps the UI decoupled from where those skill suggestions come from (local
/// rules today, a backend later).
abstract class SkillRepository {
  Future<List<Skill>> getSuggestedSkills(String dreamId);
}
