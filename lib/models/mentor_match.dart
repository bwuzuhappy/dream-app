import 'mentor.dart';

/// Qualitative strength of a mentor match. The raw numeric score is never shown
/// to the user — only these labels.
enum MatchStrength {
  strong('Strong match'),
  good('Good match'),
  potential('Potential match');

  const MatchStrength(this.label);

  final String label;

  static MatchStrength fromScore(int score) {
    if (score >= 70) return MatchStrength.strong;
    if (score >= 40) return MatchStrength.good;
    return MatchStrength.potential;
  }
}

/// A mentor paired with its computed match result.
///
/// The score is internal; the UI shows [strength] (a label) and the supported
/// [reasons], never the raw number.
class MentorMatch {
  MentorMatch({
    required this.mentor,
    required this.score,
    this.reasons = const [],
  });

  final Mentor mentor;
  final int score;

  /// Human-readable reasons, each backed by actual profile data.
  final List<String> reasons;

  MatchStrength get strength => MatchStrength.fromScore(score);
}
