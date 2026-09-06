import '../../models/course.dart';
import '../../models/learning_module.dart';
import '../../models/learning_path.dart';
import '../../models/learning_resource.dart';

/// Deterministic, local rules for recommending learning content.
///
/// Recommendations are just suggestions — they never claim the user is 'weak'
/// at anything. Future versions can be backed by a real recommendation engine
/// while keeping the same interface, separate from the UI.
class RecommendedLearningService {
  /// The skills worth focusing on next, based on the path's upcoming modules.
  /// Deterministic, deduplicated, in the order they will be needed.
  List<String> recommendSkills(LearningPath path) {
    final skills = <String>[];
    for (final module in path.upcomingModulesList) {
      final name = module.skill;
      if (name != null && name.isNotEmpty && !skills.contains(name)) {
        skills.add(name);
      }
    }
    return skills;
  }

  /// Upcoming modules worth doing next (ordered), i.e. the current module first
  /// followed by the rest of the yet-to-complete modules.
  List<LearningModule> recommendNextModules(LearningPath path) {
    return path.upcomingModulesList;
  }

  /// Resources most relevant right now: those belonging to the current (next)
  /// module, then the rest of the path's resources.
  List<LearningResource> recommendResources(LearningPath path) {
    final current = path.currentModule;
    final currentIds = <String>{
      if (current != null) ...current.resources.map((r) => r.id),
    };
    final ordered = <LearningResource>[];
    for (final resource in path.allResources) {
      if (currentIds.contains(resource.id) && !ordered.contains(resource)) {
        ordered.add(resource);
      }
    }
    for (final resource in path.allResources) {
      if (!ordered.contains(resource)) ordered.add(resource);
    }
    return ordered;
  }

  /// Courses recommended for the dream, prioritising those that target the
  /// skills the user should learn next. Deterministic ordering. When there is
  /// no learning path yet, courses are returned unchanged.
  List<Course> recommendCourses(List<Course> courses, LearningPath? path) {
    if (courses.isEmpty || path == null) return courses;
    final priority = recommendSkills(path)
        .map((s) => s.toLowerCase())
        .toSet();
    if (priority.isEmpty) return courses;

    final preferred = <Course>[];
    final rest = <Course>[];
    for (final course in courses) {
      final skill = (course.skill ?? '').toLowerCase();
      if (priority.contains(skill)) {
        preferred.add(course);
      } else {
        rest.add(course);
      }
    }
    return [...preferred, ...rest];
  }
}
