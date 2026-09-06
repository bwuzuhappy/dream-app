import 'mentor.dart';

/// The kind of community a young person can join.
enum CommunityType {
  studyGroup('Study Group'),
  careerCommunity('Career Community'),
  technologyCommunity('Technology Community'),
  scienceCommunity('Science Community'),
  entrepreneurshipCommunity('Entrepreneurship Community'),
  creativeCommunity('Creative Community'),
  sportsCommunity('Sports Community'),
  universityPreparation('University Preparation'),
  professionalCommunity('Professional Community');

  const CommunityType(this.label);

  final String label;

  static CommunityType? fromLabel(String? label) {
    for (final type in values) {
      if (type.label == label) return type;
    }
    return null;
  }
}

/// A community a young person can join to connect with others building toward
/// similar goals.
///
/// Member counts and verification always reflect the actual data — sample
/// communities are fictional and never shown with real-looking metrics that
/// imply they are genuine organizations.
class Community {
  Community({
    required this.id,
    required this.name,
    required this.description,
    this.category,
    this.field,
    this.country,
    this.isOnline = true,
    this.memberCount,
    this.rules = const [],
    this.tags = const [],
    this.verificationStatus = MentorVerificationStatus.notVerified,
    this.createdAt,
  });

  final String id;
  final String name;
  final String description;

  /// One of the [CommunityType] labels (stored as a string for flexibility).
  final String? category;
  final String? field;
  final String? country;
  final bool isOnline;
  final int? memberCount;
  final List<String> rules;
  final List<String> tags;
  final MentorVerificationStatus verificationStatus;
  final DateTime? createdAt;

  bool get isVerified =>
      verificationStatus == MentorVerificationStatus.verified;

  String get locationLabel {
    if (isOnline) return 'Online';
    return country?.isNotEmpty == true ? country! : 'In-person';
  }

  String get searchText {
    return [
      name,
      description,
      category,
      field,
      country,
      ...rules,
      ...tags,
    ].whereType<String>().join(' ').toLowerCase();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'field': field,
      'country': country,
      'isOnline': isOnline,
      'memberCount': memberCount,
      'rules': rules,
      'tags': tags,
      'verificationStatus': verificationStatus.name,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory Community.fromJson(Map<String, dynamic> json) {
    return Community(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String?,
      field: json['field'] as String?,
      country: json['country'] as String?,
      isOnline: json['isOnline'] as bool? ?? true,
      memberCount: json['memberCount'] as int?,
      rules:
          (json['rules'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
      tags:
          (json['tags'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
      verificationStatus: MentorVerificationStatus.values.firstWhere(
        (v) => v.name == json['verificationStatus'],
        orElse: () => MentorVerificationStatus.notVerified,
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}

/// A user's membership of a community.
enum CommunityMembershipStatus {
  joined('Joined'),
  left('Left'),
  pending('Pending');

  const CommunityMembershipStatus(this.label);

  final String label;

  static CommunityMembershipStatus? fromLabel(String? label) {
    for (final status in values) {
      if (status.label == label) return status;
    }
    return null;
  }
}

/// Persisted record that a user joined a community. Joining is local-only for
/// this batch; it does not imply any real-world membership.
class CommunityMembership {
  CommunityMembership({
    required this.id,
    required this.communityId,
    required this.communityName,
    this.userId,
    this.status = CommunityMembershipStatus.joined,
    this.joinedAt,
    this.leftAt,
  });

  final String id;
  final String communityId;
  final String communityName;
  final String? userId;
  CommunityMembershipStatus status;
  DateTime? joinedAt;
  DateTime? leftAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'communityId': communityId,
      'communityName': communityName,
      'userId': userId,
      'status': status.name,
      'joinedAt': joinedAt?.toIso8601String(),
      'leftAt': leftAt?.toIso8601String(),
    };
  }

  factory CommunityMembership.fromJson(Map<String, dynamic> json) {
    return CommunityMembership(
      id: json['id'] as String? ?? '',
      communityId: json['communityId'] as String? ?? '',
      communityName: json['communityName'] as String? ?? '',
      userId: json['userId'] as String?,
      status: CommunityMembershipStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => CommunityMembershipStatus.joined,
      ),
      joinedAt: json['joinedAt'] != null
          ? DateTime.tryParse(json['joinedAt'] as String)
          : null,
      leftAt: json['leftAt'] != null
          ? DateTime.tryParse(json['leftAt'] as String)
          : null,
    );
  }
}
