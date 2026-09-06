import '../../models/achievement.dart';
import '../../models/portfolio.dart';
import '../../models/project.dart';
import '../../models/skill.dart';
import '../validation.dart';

/// Builds and governs the user's public portfolio.
///
/// Principles enforced here:
/// - A portfolio exposes ONLY information the user explicitly selected.
/// - Featured projects are capped at [PortfolioPrefs.maxFeatured].
/// - Completeness is derived and must never be labelled "career readiness".
/// - Public hosting is out of scope for this batch; [publishPortfolio] is a
///   placeholder that communicates this honestly.
class PortfolioService {
  PortfolioService({
    PortfolioPrefs initialPrefs = const PortfolioPrefs(),
  }) : _prefs = initialPrefs;

  PortfolioPrefs _prefs;

  PortfolioPrefs get prefs => _prefs;

  void setPrefs(PortfolioPrefs value) => _prefs = value;

  /// The exact projects that will appear, honouring the user's selection and
  /// the 6-project cap. A project is only shown if its id was explicitly
  /// chosen.
  List<Project> featuredProjects(List<Project> allProjects) {
    final byId = {for (final p in allProjects) p.id: p};
    final selected = _prefs.featuredProjectIds
        .map((id) => byId[id])
        .whereType<Project>()
        .toList();
    // Order by the user's chosen order, then drop any beyond the cap.
    return selected.take(PortfolioPrefs.maxFeatured).toList();
  }

  /// The featured skills resolved against the current skill list, in the order
  /// the user selected them.
  List<Skill> featuredSkills(List<Skill> allSkills) {
    final byId = {for (final s in allSkills) s.id: s};
    return _prefs.featuredSkillIds
        .map((id) => byId[id])
        .whereType<Skill>()
        .toList();
  }

  /// Selects (adds) a project to the featured set. Returns the new featured id
  /// list. Refuses to exceed [PortfolioPrefs.maxFeatured].
  List<String> selectFeaturedProject(String projectId, List<String> current) {
    if (current.contains(projectId)) return current;
    if (current.length >= PortfolioPrefs.maxFeatured) return current;
    return [...current, projectId];
  }

  /// Removes a project from the featured set.
  List<String> deselectFeaturedProject(String projectId, List<String> current) {
    return current.where((id) => id != projectId).toList();
  }

  /// Toggles a skill in the featured set.
  List<String> toggleFeaturedSkill(String skillId, List<String> current) {
    if (current.contains(skillId)) {
      return current.where((id) => id != skillId).toList();
    }
    return [...current, skillId];
  }

  /// Validates the headline and bio lengths for the edit screen. Lenient: only
  /// reports over-length, never throws.
  ({bool headlineOk, bool bioOk}) validateCopy({
    required String headline,
    required String bio,
  }) {
    return (
      headlineOk: headline.trim().length <= 80,
      bioOk: bio.trim().length <= 500,
    );
  }

  /// Builds the derived portfolio view from the current preferences and the
  /// user's collected data.
  Portfolio buildPortfolio({
    required List<String> educationTitles,
  }) {
    return Portfolio(
      preferences: _prefs,
      educationTitles: educationTitles,
    );
  }

  /// Whether a headline/bio value is a valid URL. Delegates to [Validation]
  /// (empty is allowed, no HTTPS requirement).
  bool isValidUrl(String? value) => Validation.isValidUrl(value);

  /// Publishes the portfolio to a public host.
  ///
  /// Public hosting / external portfolio APIs are out of scope for this batch.
  /// Returns a status message so UI can communicate this honestly rather than
  /// pretending it succeeded.
  Future<PortfolioPublishResult> publishPortfolio() async {
    return const PortfolioPublishResult(
      published: false,
      message: 'Public portfolio hosting is coming soon. '
          'Your portfolio is saved on this device for now.',
    );
  }

  /// Removes a project from the active portfolio by id. No-op if the project
  /// isn't featured.
  List<String> removeProjectFromPortfolio(String projectId, List<String> current) {
    return deselectFeaturedProject(projectId, current);
  }

  /// Quick validation hint: a demo/achievement reference could be empty; this
  /// simply normalizes it.
  static String normalizeReference(String? value) {
    return (value?.trim() ?? '');
  }

  /// Counts how many of the collected achievements are referenced in the
  /// portfolio. For this batch achievements are shown in aggregate (not
  /// individually featured), so all tracked achievements count when enabled.
  int featuredAchievementCount(
    List<Achievement> achievements, {
    required bool showAchievements,
  }) {
    if (!showAchievements) return 0;
    return achievements.length;
  }
}

/// Result of a portfolio publish attempt.
class PortfolioPublishResult {
  const PortfolioPublishResult({required this.published, required this.message});

  final bool published;
  final String message;
}
