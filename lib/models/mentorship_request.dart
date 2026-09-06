/// Status of a mentorship request.
enum MentorshipRequestStatus {
  pending('Pending'),
  accepted('Accepted'),
  declined('Declined'),
  cancelled('Cancelled'),
  completed('Completed');

  const MentorshipRequestStatus(this.label);

  final String label;

  static MentorshipRequestStatus? fromLabel(String? label) {
    for (final status in values) {
      if (status.label == label) return status;
    }
    return null;
  }

  String get description {
    switch (this) {
      case MentorshipRequestStatus.pending:
        return 'Waiting for response';
      case MentorshipRequestStatus.accepted:
        return 'Mentorship connection accepted';
      case MentorshipRequestStatus.declined:
        return 'Request was declined';
      case MentorshipRequestStatus.cancelled:
        return 'Request cancelled';
      case MentorshipRequestStatus.completed:
        return 'Mentorship completed';
    }
  }
}

/// A request from a user to a mentor.
///
/// Creating a request never implies acceptance — the mentor must respond.
class MentorshipRequest {
  MentorshipRequest({
    required this.id,
    required this.mentorId,
    required this.mentorName,
    this.userId,
    this.message,
    this.status = MentorshipRequestStatus.pending,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String mentorId;
  final String mentorName;
  final String? userId;
  final String? message;
  MentorshipRequestStatus status;
  final DateTime createdAt;
  DateTime? updatedAt;

  MentorshipRequest copyWith({MentorshipRequestStatus? status, DateTime? updatedAt}) {
    return MentorshipRequest(
      id: id,
      mentorId: mentorId,
      mentorName: mentorName,
      userId: userId,
      message: message,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mentorId': mentorId,
      'mentorName': mentorName,
      'userId': userId,
      'message': message,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory MentorshipRequest.fromJson(Map<String, dynamic> json) {
    return MentorshipRequest(
      id: json['id'] as String? ?? '',
      mentorId: json['mentorId'] as String? ?? '',
      mentorName: json['mentorName'] as String? ?? '',
      userId: json['userId'] as String?,
      message: json['message'] as String?,
      status: MentorshipRequestStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => MentorshipRequestStatus.pending,
      ),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }
}
