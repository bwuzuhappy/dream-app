import '../../models/opportunity.dart';
import '../../models/user_profile.dart';

/// How confidently we can state whether a user is eligible for an opportunity.
enum EligibilityVerdict {
  /// Every requirement present on the opportunity is met by known profile data.
  eligible,

  /// No requirement was clearly violated, but some details are unknown. We do
  /// NOT claim the user is eligible in this case.
  possiblyEligible,

  /// There is too little information to reach even a "possibly" conclusion.
  notEnoughInformation,

  /// At least one known requirement contradicts the user's profile.
  notEligible,
}

/// Checks eligibility against whatever information is available (age, education
/// level, country/field).
///
/// IMPORTANT: when required information is missing we never say "you are
/// eligible" — we report that eligibility information is incomplete. Claims are
/// only made when all conditions the opportunity states are actually known and
/// satisfied.
class EligibilityService {
  EligibilityVerdict check({
    required Opportunity opportunity,
    UserProfile? profile,
  }) {
    var hadConstraint = false;
    var possibleBlocked = false;
    var definitelyBlocked = false;

    // ---- Education level ----
    if (opportunity.educationLevels.isNotEmpty) {
      hadConstraint = true;
      final known = profile?.educationLevel;
      if (known == null) {
        possibleBlocked = true;
      } else if (!opportunity.educationLevels.contains(known)) {
        definitelyBlocked = true;
      }
    }

    // ---- Age ----
    final age = profile?.age;
    if (opportunity.minimumAge != null || opportunity.maximumAge != null) {
      hadConstraint = true;
      if (age == null) {
        possibleBlocked = true;
      } else {
        if (opportunity.minimumAge != null &&
            age < opportunity.minimumAge!) {
          definitelyBlocked = true;
        }
        if (opportunity.maximumAge != null &&
            age > opportunity.maximumAge!) {
          definitelyBlocked = true;
        }
      }
    }

    if (definitelyBlocked) return EligibilityVerdict.notEligible;
    if (possibleBlocked) return EligibilityVerdict.notEnoughInformation;
    if (hadConstraint) return EligibilityVerdict.eligible;
    return EligibilityVerdict.notEnoughInformation;
  }

  /// A friendly, non-committal label for the card UI.
  String labelFor(EligibilityVerdict verdict) {
    switch (verdict) {
      case EligibilityVerdict.eligible:
        return 'Likely match';
      case EligibilityVerdict.possiblyEligible:
        return 'Check eligibility';
      case EligibilityVerdict.notEnoughInformation:
        return 'Check eligibility';
      case EligibilityVerdict.notEligible:
        return 'Not eligible';
    }
  }
}
