/// Verification state of a mentor profile.
///
/// Only [verified] mentors receive the prominent "Verified Mentor" label.
/// Development mentors are clearly fictional and never represented as real,
/// verified professionals unless the data genuinely supports it.
enum MentorVerificationStatus {
  pending('Pending'),
  verified('Verified'),
  notVerified('Not Verified');

  const MentorVerificationStatus(this.label);

  final String label;

  static MentorVerificationStatus? fromLabel(String? label) {
    for (final status in values) {
      if (status.label == label) return status;
    }
    return null;
  }
}

/// A person who can guide a young person toward their dream.
///
/// Mentor profiles expose professional information ONLY. They never include
/// private contact details (phone, private email, home address, exact
/// location).
class Mentor {
  Mentor({
    required this.id,
    required this.displayName,
    this.headline,
    this.bio,
    this.field,
    this.specialties = const [],
    this.skills = const [],
    this.experienceSummary,
    this.education = const [],
    this.country,
    this.languages = const [],
    this.availability,
    this.verificationStatus = MentorVerificationStatus.notVerified,
    this.organization,
    this.profileImageUrl,
  });

  final String id;
  final String displayName;
  final String? headline;
  final String? bio;
  final String? field;
  final List<String> specialties;
  final List<String> skills;
  final String? experienceSummary;
  final List<String> education;
  final String? country;
  final List<String> languages;
  final String? availability;
  final MentorVerificationStatus verificationStatus;
  final String? organization;
  final String? profileImageUrl;

  bool get isVerified =>
      verificationStatus == MentorVerificationStatus.verified;

  /// Lowercased searchable text across name, headline, field, specialties,
  /// skills, organization, country and languages.
  String get searchText {
    return [
      displayName,
      headline,
      field,
      organization,
      country,
      ...specialties,
      ...skills,
      ...languages,
    ].whereType<String>().join(' ').toLowerCase();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'headline': headline,
      'bio': bio,
      'field': field,
      'specialties': specialties,
      'skills': skills,
      'experienceSummary': experienceSummary,
      'education': education,
      'country': country,
      'languages': languages,
      'availability': availability,
      'verificationStatus': verificationStatus.name,
      'organization': organization,
      'profileImageUrl': profileImageUrl,
    };
  }

  factory Mentor.fromJson(Map<String, dynamic> json) {
    return Mentor(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      headline: json['headline'] as String?,
      bio: json['bio'] as String?,
      field: json['field'] as String?,
      specialties:
          (json['specialties'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
      skills:
          (json['skills'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
      experienceSummary: json['experienceSummary'] as String?,
      education:
          (json['education'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
      country: json['country'] as String?,
      languages:
          (json['languages'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(),
      availability: json['availability'] as String?,
      verificationStatus: MentorVerificationStatus.values.firstWhere(
        (v) => v.name == json['verificationStatus'],
        orElse: () => MentorVerificationStatus.notVerified,
      ),
      organization: json['organization'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
    );
  }
}
