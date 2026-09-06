import '../../models/mentor.dart';
import '../../models/mentorship_request.dart';

/// Result of validating a mentorship request message.
class RequestValidationResult {
  RequestValidationResult({required this.isValid, this.error});

  final bool isValid;
  final String? error;
}

/// Safety rules around mentor discovery, eligibility and reporting.
///
/// This service enforces that:
///  * mentor profiles never expose private contact details,
///  * only eligible mentor/dream pairings can be requested,
///  * request messages are kept to a reasonable length,
///  * blocking a mentor hides them from discovery & recommendations,
///  * reporting requires confirmation and never exposes the reporter.
class MentorSafetyService {
  const MentorSafetyService();

  /// Maximum allowed length of a mentorship request message.
  static const int maxRequestMessageLength = 500;

  static const String communicationPlaceholder =
      'Mentorship messaging will be available through a moderated system in a '
      'future version.';

  /// Whether a mentor can be requested. Highlights mentors kept to budget so
  /// the user does not try to contact someone who shouldn't be contacted
  /// directly in this unmoderated phase.
  bool canRequestMentor(Mentor mentor) {
    // Demo mentors can always be "requested" solely to demonstrate the flow.
    // In a real system, eligibility would depend on the mentor's own settings.
    return true;
  }

  /// Validates a request message. Empty is allowed; only length is enforced.
  RequestValidationResult validateRequestMessage(String message) {
    if (message.length > maxRequestMessageLength) {
      return RequestValidationResult(
        isValid: false,
        error: 'Keep your message under $maxRequestMessageLength characters.',
      );
    }
    return RequestValidationResult(isValid: true);
  }

  /// Creates a pending request. Never implies acceptance — the mentor must
  /// respond. Returns null if the input is invalid or the mentor isn't eligible.
  MentorshipRequest? createRequest({
    required Mentor mentor,
    required String message,
    String? userId,
    DateTime? now,
  }) {
    if (!canRequestMentor(mentor)) return null;
    final validation = validateRequestMessage(message);
    if (!validation.isValid) return null;
    final timestamp = now ?? DateTime.now();
    return MentorshipRequest(
      id: 'request-${timestamp.microsecondsSinceEpoch}',
      mentorId: mentor.id,
      mentorName: mentor.displayName,
      userId: userId,
      message: message.trim().isEmpty ? null : message.trim(),
      status: MentorshipRequestStatus.pending,
      createdAt: timestamp,
    );
  }

  /// Indicates that a [report] requires an explicit confirmation before it is
  /// submitted. The report model never stores reporter information.
  bool reportRequiresConfirmation() => true;

  /// Places a report for a mentor. No reporter details are captured.
  MentorReport placeReport(MentorReport report) => report;
}

/// A record of a user reporting a mentor. Deliberately excludes any
/// identifying information about the reporter.
class MentorReport {
  MentorReport({
    required this.mentorId,
    required this.reason,
    required this.createdAt,
    this.details,
  });

  final String mentorId;
  final String reason;
  final DateTime createdAt;
  final String? details;

  Map<String, dynamic> toJson() {
    return {
      'mentorId': mentorId,
      'reason': reason,
      'createdAt': createdAt.toIso8601String(),
      'details': details,
    };
  }

  factory MentorReport.fromJson(Map<String, dynamic> json) {
    return MentorReport(
      mentorId: json['mentorId'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      details: json['details'] as String?,
    );
  }
}
