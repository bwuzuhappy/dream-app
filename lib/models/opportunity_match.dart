import 'opportunity.dart';

/// A single recommendation result: the matched opportunity, its transparent
/// recommendation score and the human-readable reasons behind the match.
///
/// The raw score is used only for internal ranking and is not shown to users.
class OpportunityMatch {
  const OpportunityMatch({
    required this.opportunity,
    required this.score,
    this.reasons = const [],
  });

  final Opportunity opportunity;
  final int score;
  final List<String> reasons;

  OpportunityMatch copyWith({
    int? score,
    List<String>? reasons,
  }) {
    return OpportunityMatch(
      opportunity: opportunity,
      score: score ?? this.score,
      reasons: reasons ?? this.reasons,
    );
  }
}
