import '../../models/dream.dart';
import '../../models/enums.dart';
import '../../models/opportunity.dart';
import '../../models/opportunity_match.dart';
import '../../models/roadmap.dart';
import '../../models/roadmap_step.dart';
import '../../models/user_profile.dart';

/// Local, transparent recommendation scoring for opportunities.
///
/// The weights below are intentional and documented (they are a recommendation
/// ranking, NOT a claim of eligibility):
///
/// ```text
/// Category match        +30
/// Field match           +25
/// Education match       +20
/// Skill match           +10
/// Location match        +10
/// Roadmap relevance      +5
/// ```
///
/// Higher is a better match. The raw score is used only for ranking and is not
/// shown to users. Reasons are only given when supported by actual data.
class RecommendationService {
  static const int categoryMatchScore = 30;
  static const int fieldMatchScore = 25;
  static const int educationMatchScore = 20;
  static const int skillMatchScore = 10;
  static const int locationMatchScore = 10;
  static const int roadmapRelevanceScore = 5;

  /// Scores all opportunities against the given context and returns them
  /// sorted by score, highest first. Callers read only [OpportunityMatch.score]
  /// for internal ordering and [OpportunityMatch.reasons] for display.
  List<OpportunityMatch> recommend({
    required List<Opportunity> opportunities,
    Dream? dream,
    UserProfile? profile,
    Roadmap? roadmap,
  }) {
    final matches = <OpportunityMatch>[];
    for (final opportunity in opportunities) {
      matches.add(_match(opportunity, dream: dream, profile: profile, roadmap: roadmap));
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }

  OpportunityMatch _match(
    Opportunity opportunity, {
    Dream? dream,
    UserProfile? profile,
    Roadmap? roadmap,
  }) {
    final reasons = <String>[];
    var score = 0;

    final category = _matchCategory(opportunity, dream);
    score += category.score;
    reasons.addAll(category.reasons);

    final field = _matchField(opportunity, dream);
    score += field.score;
    reasons.addAll(field.reasons);

    final education = _matchEducation(opportunity, profile);
    score += education.score;
    reasons.addAll(education.reasons);

    final location = _matchLocation(opportunity, profile);
    score += location.score;
    reasons.addAll(location.reasons);

    final skill = _matchSkills(opportunity, dream, roadmap);
    score += skill.score;
    reasons.addAll(skill.reasons);

    final roadmapRelevance = _matchRoadmap(opportunity, roadmap);
    score += roadmapRelevance.score;
    reasons.addAll(roadmapRelevance.reasons);

    return OpportunityMatch(
      opportunity: opportunity,
      score: score,
      reasons: reasons,
    );
  }

  ({int score, List<String> reasons}) _matchCategory(
    Opportunity opportunity,
    Dream? dream,
  ) {
    final category = dream?.category;
    final oppCategory = opportunity.category ?? opportunity.field ?? '';
    if (category == null || oppCategory.isEmpty) {
      return (score: 0, reasons: const []);
    }
    if (_normalize(oppCategory) == _normalize(category.label)) {
      return (
        score: categoryMatchScore,
        reasons: ['Matches your ${category.label} pathway'],
      );
    }
    return (score: 0, reasons: const []);
  }

  ({int score, List<String> reasons}) _matchField(
    Opportunity opportunity,
    Dream? dream,
  ) {
    final category = dream?.category;
    final field = opportunity.field;
    if (category == null || field == null) {
      return (score: 0, reasons: const []);
    }
    if (_normalize(field) == _normalize(category.label) ||
        _fieldSynonymOfCategory(field)) {
      return (score: fieldMatchScore, reasons: ['Related to your interest area']);
    }
    return (score: 0, reasons: const []);
  }

  ({int score, List<String> reasons}) _matchEducation(
    Opportunity opportunity,
    UserProfile? profile,
  ) {
    final levels = opportunity.educationLevels;
    final known = profile?.educationLevel;
    if (levels.isEmpty || known == null) {
      return (score: 0, reasons: const []);
    }
    if (_levelCompatible(levels, known)) {
      return (
        score: educationMatchScore,
        reasons: ['Available to your education level'],
      );
    }
    // Not compatible -> no positive signal (conservative, no eligibility claim).
    return (score: 0, reasons: const []);
  }

  ({int score, List<String> reasons}) _matchLocation(
    Opportunity opportunity,
    UserProfile? profile,
  ) {
    // Remote is always a potential match when the user's country is unknown but
    // location is a soft signal. If the user has a country set and the
    // opportunity is remote, that is still a good location match.
    if (opportunity.isRemote) {
      return (score: locationMatchScore, reasons: const ['Remote']);
    }
    final country = profile?.country;
    final oppCountry = _normalize(opportunity.country ?? opportunity.location ?? '');
    if (country == null || oppCountry.isEmpty) {
      return (score: 0, reasons: const []);
    }
    if (_normalize(country) == oppCountry) {
      return (score: locationMatchScore, reasons: ['Available in your country']);
    }
    if (opportunity.isInternational) {
      return (score: 0, reasons: const ['International']);
    }
    return (score: 0, reasons: const []);
  }

  ({int score, List<String> reasons}) _matchSkills(
    Opportunity opportunity,
    Dream? dream,
    Roadmap? roadmap,
  ) {
    final oppSkills = opportunity.skills;
    if (oppSkills.isEmpty) return (score: 0, reasons: const []);

    final known = <String>{
      if (roadmap != null)
        for (final step in roadmap.steps) ...step.skills,
    };
    for (final oppSkill in oppSkills) {
      if (known.any((k) => _normalize(k) == _normalize(oppSkill))) {
        return (
          score: skillMatchScore,
          reasons: ['Builds a skill on your roadmap'],
        );
      }
    }
    return (score: 0, reasons: const []);
  }

  ({int score, List<String> reasons}) _matchRoadmap(
    Opportunity opportunity,
    Roadmap? roadmap,
  ) {
    if (roadmap == null) return (score: 0, reasons: const []);
    final hasOpportunityStep = roadmap.steps.any(
      (s) =>
          s.category == RoadmapStepCategory.opportunity ||
          s.category == RoadmapStepCategory.application ||
          s.category == RoadmapStepCategory.career,
    );
    if (hasOpportunityStep) {
      return (score: roadmapRelevanceScore, reasons: ['Relevant to your current roadmap']);
    }
    return (score: 0, reasons: const []);
  }

  bool _levelCompatible(List<EducationLevel> levels, EducationLevel known) {
    // Treat High School and Secondary School as one family, University/College
    // as another, to avoid false negatives on equivalent labels.
    final family = _levelFamily(known);
    return levels.any((l) => _levelFamily(l) == family);
  }

  int _levelFamily(EducationLevel level) {
    switch (level) {
      case EducationLevel.secondarySchool:
      case EducationLevel.highSchool:
        return 1;
      case EducationLevel.university:
      case EducationLevel.college:
      case EducationLevel.vocationalTraining:
        return 2;
      case EducationLevel.graduate:
        return 3;
      case EducationLevel.notStudying:
        return 4;
    }
  }

  Set<String> _fieldSynonymSet() =>
      const {'Computer Science', 'Programming', 'Software', 'Information Technology'};

  bool _fieldSynonymOfCategory(String field) {
    // Simple heuristic: a field containing the category keyword is treated as a
    // field match.
    return _fieldSynonymSet().any(
      (s) =>
          _normalize(field).contains(_normalize(s)) ||
          _normalize(s).contains(_normalize(field)),
    );
  }

  String _normalize(String value) => value.trim().toLowerCase();
}
