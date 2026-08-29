import 'enums.dart';

/// Personal profile of the young person using the app.
///
/// Only non-sensitive, useful information is collected. Database/API-ready.
class UserProfile {
  UserProfile({
    required this.id,
    required this.firstName,
    this.age,
    this.country,
    this.educationLevel,
    this.onboardingCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String firstName;
  final int? age;
  final String? country;
  final EducationLevel? educationLevel;
  bool onboardingCompleted;
  final DateTime createdAt;
  DateTime updatedAt;

  UserProfile copyWith({
    String? firstName,
    int? age,
    bool clearAge = false,
    String? country,
    EducationLevel? educationLevel,
    bool? onboardingCompleted,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id,
      firstName: firstName ?? this.firstName,
      age: clearAge ? null : (age ?? this.age),
      country: country ?? this.country,
      educationLevel: educationLevel ?? this.educationLevel,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static const _eduField = 'educationLevel';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'age': age,
      'country': country,
      _eduField: educationLevel?.label,
      'onboardingCompleted': onboardingCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      firstName: json['firstName'] as String? ?? '',
      age: json['age'] as int?,
      country: json['country'] as String?,
      educationLevel: EducationLevel.fromLabel(json[_eduField] as String?),
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
