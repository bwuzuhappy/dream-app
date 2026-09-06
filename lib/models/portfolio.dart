/// User's preferences for what appears in their (public) portfolio.
///
/// A portfolio only ever exposes information the user has explicitly opted in
/// to showing. See [PortfolioPrefs.featuredSkillIds] and
/// [PortfolioPrefs.featuredProjectIds] (capped at [PortfolioPrefs.maxFeatured]).
class PortfolioPrefs {
  const PortfolioPrefs({
    this.headline,
    this.bio,
    this.featuredSkillIds = const [],
    this.featuredProjectIds = const [],
    this.showEducation = true,
    this.showAchievements = true,
    this.updatedAt,
  });

  /// The maximum number of projects that may be featured at once.
  static const int maxFeatured = 6;

  final String? headline;
  final String? bio;

  /// Skill ids the user chose to highlight (an explicit opt-in; nothing is
  /// auto-published).
  final List<String> featuredSkillIds;

  /// Project ids the user chose to feature. Capped at [maxFeatured].
  final List<String> featuredProjectIds;

  /// Whether to include education in the public portfolio.
  final bool showEducation;

  /// Whether to include achievements in the public portfolio.
  final bool showAchievements;
  final DateTime? updatedAt;

  PortfolioPrefs copyWith({
    String? headline,
    String? bio,
    List<String>? featuredSkillIds,
    List<String>? featuredProjectIds,
    bool? showEducation,
    bool? showAchievements,
    DateTime? updatedAt,
  }) {
    // Distinguish "cleared" (explicitly null) from "unchanged" via sentinels.
    return PortfolioPrefs(
      headline: headline ?? this.headline,
      bio: bio ?? this.bio,
      featuredSkillIds: featuredSkillIds ?? this.featuredSkillIds,
      featuredProjectIds: featuredProjectIds ?? this.featuredProjectIds,
      showEducation: showEducation ?? this.showEducation,
      showAchievements: showAchievements ?? this.showAchievements,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Returns a copy with [projectId] removed from the featured projects.
  PortfolioPrefs copyWithFeaturedRemoved(String projectId) {
    return PortfolioPrefs(
      headline: headline,
      bio: bio,
      featuredSkillIds: featuredSkillIds,
      featuredProjectIds:
          featuredProjectIds.where((id) => id != projectId).toList(),
      showEducation: showEducation,
      showAchievements: showAchievements,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'headline': headline,
      'bio': bio,
      'featuredSkillIds': featuredSkillIds,
      'featuredProjectIds': featuredProjectIds,
      'showEducation': showEducation,
      'showAchievements': showAchievements,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory PortfolioPrefs.fromJson(Map<String, dynamic> json) {
    return PortfolioPrefs(
      headline: json['headline'] as String?,
      bio: json['bio'] as String?,
      featuredSkillIds: (json['featuredSkillIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      featuredProjectIds: (json['featuredProjectIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      showEducation: json['showEducation'] as bool? ?? true,
      showAchievements: json['showAchievements'] as bool? ?? true,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'] as String),
    );
  }
}

/// A section of the portfolio used when measuring how complete it is.
enum PortfolioSection {
  headline,
  bio,
  skills,
  projects,
  education,
  achievements;
}

/// The derived, read-only view of a user's portfolio.
///
/// This is built from the user's [PortfolioPrefs] plus their collected data
/// (projects, education, achievements). Completeness here reflects how much of
/// the portfolio is filled — it must never be labelled "career readiness".
class Portfolio {
  Portfolio({
    required this.preferences,
    this.educationTitles = const [],
  });

  final PortfolioPrefs preferences;

  /// Education pathway titles chosen alongside the user's dream (for display).
  final List<String> educationTitles;

  bool get hasHeadline => (preferences.headline?.trim().isNotEmpty ?? false);

  bool get hasBio => (preferences.bio?.trim().isNotEmpty ?? false);

  bool get hasSkills => preferences.featuredSkillIds.isNotEmpty;

  bool get hasProjects => preferences.featuredProjectIds.isNotEmpty;

  bool get hasEducation =>
      preferences.showEducation && educationTitles.isNotEmpty;

  bool get hasAchievements => preferences.showAchievements;

  /// The sections that are currently filled for this portfolio.
  Set<PortfolioSection> get completedSections {
    final sections = <PortfolioSection>{};
    if (hasHeadline) sections.add(PortfolioSection.headline);
    if (hasBio) sections.add(PortfolioSection.bio);
    if (hasSkills) sections.add(PortfolioSection.skills);
    if (hasProjects) sections.add(PortfolioSection.projects);
    if (hasEducation) sections.add(PortfolioSection.education);
    if (hasAchievements) sections.add(PortfolioSection.achievements);
    return sections;
  }

  static const int _totalSections = 6;

  bool get isComplete => completedSections.length >= _totalSections;

  /// Fraction (0.0–1.0) of portfolio sections filled.
  double get completeness {
    return completedSections.length / _totalSections;
  }

  /// Whole-number percentage (0–100) of the portfolio filled.
  int get completenessPercent => (completeness * 100).round();
}
