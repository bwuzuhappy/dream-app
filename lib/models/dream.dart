import 'enums.dart';

/// A young person's real-life dream: an ambition, career, education aspiration
/// or life objective.
///
/// This is deliberately NOT a sleep-dream. It represents the goal the person
/// wants to turn into an achievable pathway.
class Dream {
  Dream({
    required this.id,
    required this.title,
    this.description,
    this.category,
    this.currentStage,
    this.challenges = const [],
    this.targetCareer,
    this.targetEducation,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// Short ambition statement, e.g. "Become a software engineer".
  final String title;

  /// Optional longer description.
  final String? description;

  final DreamCategory? category;
  final CurrentStage? currentStage;
  final List<DreamChallenge> challenges;

  final String? targetCareer;
  final String? targetEducation;

  final DateTime createdAt;
  final DateTime updatedAt;

  Dream copyWith({
    String? title,
    String? description,
    bool clearDescription = false,
    DreamCategory? category,
    bool clearCategory = false,
    CurrentStage? currentStage,
    bool clearCurrentStage = false,
    List<DreamChallenge>? challenges,
    String? targetCareer,
    String? targetEducation,
    DateTime? updatedAt,
  }) {
    return Dream(
      id: id,
      title: title ?? this.title,
      description: clearDescription ? null : (description ?? this.description),
      category: clearCategory ? null : (category ?? this.category),
      currentStage: clearCurrentStage
          ? null
          : (currentStage ?? this.currentStage),
      challenges: challenges ?? this.challenges,
      targetCareer: targetCareer ?? this.targetCareer,
      targetEducation: targetEducation ?? this.targetEducation,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static const _catField = 'category';
  static const _stageField = 'currentStage';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      _catField: category?.label,
      _stageField: currentStage?.label,
      'challenges': challenges.map((c) => c.label).toList(),
      'targetCareer': targetCareer,
      'targetEducation': targetEducation,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Dream.fromJson(Map<String, dynamic> json) {
    return Dream(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      category: DreamCategory.fromLabel(json[_catField] as String?),
      currentStage: CurrentStage.fromLabel(json[_stageField] as String?),
      challenges: (json['challenges'] as List<dynamic>? ?? const [])
          .map((e) => DreamChallenge.fromLabel(e as String?))
          .whereType<DreamChallenge>()
          .toList(),
      targetCareer: json['targetCareer'] as String?,
      targetEducation: json['targetEducation'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
