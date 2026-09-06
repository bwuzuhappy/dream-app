import '../../data/demo_mentors.dart';
import '../../models/enums.dart';
import '../../models/mentor.dart';
import '../../models/mentor_match.dart';

/// Context describing the user's dream and background, used to match mentors.
class MentorMatchContext {
  MentorMatchContext({
    this.dream,
    this.dreamCategory,
    this.careerInterests = const [],
    this.targetSkills = const [],
    this.languages = const [],
    this.country,
  });

  final String? dream;
  final DreamCategory? dreamCategory;
  final List<String> careerInterests;
  final List<String> targetSkills;
  final List<String> languages;
  final String? country;
}

/// Deterministic mentor discovery and matching.
///
/// The recommended mentors are the [DemoMentors] (clearly fictional). The match
/// score is never shown directly — the UI shows the qualitative [MatchStrength]
/// label and [MentorMatch.reasons] that are backed by real profile data.
class MentorEngine {
  const MentorEngine();

  /// Weight used when a mentor's category/field overlaps the user's dream.
  static const int dreamCategoryWeight = 30;
  static const int fieldWeight = 25;
  static const int skillOverlapWeight = 15;
  static const int careerInterestWeight = 15;
  static const int languageWeight = 10;
  static const int locationWeight = 5;

  /// All discoverable mentors.
  List<Mentor> get allMentors => DemoMentors.all;

  /// The mentors the user can discover (demo catalog, minus any blocked ids).
  List<Mentor> discoverableMentors(Set<String> blockedMentorIds) {
    return DemoMentors.all
        .where((m) => !blockedMentorIds.contains(m.id))
        .toList();
  }

  /// Returns a mentor by id, or null if not found (also not returned when
  /// blocked).
  Mentor? getMentor(String id, {Set<String> blockedMentorIds = const {}}) {
    if (blockedMentorIds.contains(id)) return null;
    for (final mentor in DemoMentors.all) {
      if (mentor.id == id) return mentor;
    }
    return null;
  }

  /// Computes the match for a single mentor against a user context.
  MentorMatch matchMentor(Mentor mentor, MentorMatchContext context) {
    var score = 0;
    final reasons = <String>[];

    // Dream category (+30)
    final dreamCategory = context.dreamCategory?.label;
    if (dreamCategory != null &&
        mentor.field != null &&
        _sameField(mentor.field!, dreamCategory)) {
      score += dreamCategoryWeight;
      reasons.add('Field aligns with your dream category');
      // Track the reason as supported; see below.
    }

    // Field overlap (+25)
    if (mentor.field != null &&
        (context.careerInterests.isNotEmpty || context.dream != null)) {
      final fieldList = [mentor.field!];
      final interestMatches =
          _overlap(fieldList, context.careerInterests).isNotEmpty ||
              _textOverlaps(mentor.field, context.dream);
      if (interestMatches) {
        score += fieldWeight;
        if (!reasons.contains('Field aligns with your dream category')) {
          reasons.add('Background matches your area of interest');
        }
      }
    }

    // Skill overlap (+15)
    final overlap = _overlap(mentor.skills, context.targetSkills);
    if (overlap.isNotEmpty) {
      score += skillOverlapWeight;
      reasons.add('Knows ${_join(overlap)}');
    }

    // Career interest (+15)
    if (mentor.field != null &&
        context.careerInterests.isNotEmpty &&
        _overlap([mentor.field!], context.careerInterests).isNotEmpty) {
      score += careerInterestWeight;
      reasons.add('Matches your career interests');
    }

    // Language (+10)
    if (context.languages.isNotEmpty &&
        _overlap(mentor.languages, context.languages).isNotEmpty) {
      score += languageWeight;
      reasons.add('Shares a language with you');
    }

    // Location relevance (+5)
    if (context.country != null &&
        mentor.country != null &&
        _countriesRelevant(mentor.country!, context.country!)) {
      score += locationWeight;
      reasons.add('Based in ${mentor.country}');
    }

    return MentorMatch(mentor: mentor, score: score, reasons: reasons);
  }

  /// Returns matched mentors (with reasons/strength), highest score first.
  List<MentorMatch> getRecommendedMentors(
    MentorMatchContext context, {
    Set<String> blockedMentorIds = const {},
    int limit = 10,
  }) {
    final mentors =
        discoverableMentors(blockedMentorIds)
            .map((m) => matchMentor(m, context))
            .toList();
    mentors.sort((a, b) => b.score.compareTo(a.score));
    if (limit > 0 && mentors.length > limit) {
      return mentors.sublist(0, limit);
    }
    return mentors;
  }

  /// Searches mentors by text (name, headline, field, specialties, skills,
  /// organization, country, languages).
  List<MentorMatch> searchMentors(
    String query, {
    Set<String> blockedMentorIds = const {},
    MentorMatchContext? context,
  }) {
    final q = query.trim().toLowerCase();
    final all =
        discoverableMentors(blockedMentorIds).where((m) {
          if (q.isEmpty) return true;
          return m.searchText.contains(q);
        }).toList();
    if (context != null) {
      final matches =
          all.map((m) => matchMentor(m, context)).toList()
            ..sort((a, b) => b.score.compareTo(a.score));
      return matches;
    }
    return all
        .map((m) => MentorMatch(mentor: m, score: 0))
        .toList();
  }

  /// Applies filters: optional field and verification requirement.
  List<Mentor> filterMentors(
    List<Mentor> mentors, {
    String? field,
    bool verifiedOnly = false,
  }) {
    var list = mentors;
    if (field != null && field.trim().isNotEmpty) {
      final f = field.trim().toLowerCase();
      list = list.where((m) => (m.field ?? '').toLowerCase() == f).toList();
    }
    if (verifiedOnly) {
      list = list.where((m) => m.isVerified).toList();
    }
    return list;
  }

  /// Distinct fields present across discoverable mentors (for filter chips).
  List<String> get availableFields {
    final fields = <String>{};
    for (final mentor in DemoMentors.all) {
      if (mentor.field != null && mentor.field!.isNotEmpty) {
        fields.add(mentor.field!);
      }
    }
    final list = fields.toList();
    list.sort();
    return list;
  }

  // ---- Helpers ----

  static bool _sameField(String mentorField, String categoryLabel) {
    return mentorField.toLowerCase() == categoryLabel.toLowerCase();
  }

  static bool _textOverlaps(String? mentorText, String? userText) {
    if (mentorText == null || userText == null) return false;
    final words = userText
        .toLowerCase()
        .split(RegExp(r'[\s,]+'))
        .where((w) => w.length > 2)
        .toSet();
    final field = mentorText.toLowerCase();
    for (final word in words) {
      if (field.contains(word)) return true;
    }
    return false;
  }

  static List<String> _overlap(List<String>? a, List<String>? b) {
    if (a == null || b == null || a.isEmpty || b.isEmpty) return const [];
    final bLower = b.map((e) => e.toLowerCase()).toSet();
    return a.where((e) => bLower.contains(e.toLowerCase())).toList();
  }

  static String _join(List<String> items) {
    if (items.isEmpty) return '';
    if (items.length == 1) return items.first;
    return '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
  }

  static bool _countriesRelevant(String mentorCountry, String userCountry) {
    return mentorCountry.toLowerCase() == userCountry.toLowerCase();
  }
}
