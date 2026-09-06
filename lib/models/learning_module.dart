import 'course.dart';
import 'learning_resource.dart';

/// A single ordered unit of learning inside a [LearningPath].
///
/// A learning path consists of ordered modules. Completion of a module is the
/// source of learning and skill progress — it is never hardcoded.
class LearningModule {
  LearningModule({
    required this.id,
    required this.learningPathId,
    required this.title,
    this.description,
    this.order = 0,
    this.estimatedMinutes,
    this.isCompleted = false,
    this.resources = const [],
    this.skill,
    this.level,
  });

  final String id;
  final String learningPathId;
  final String title;
  final String? description;
  final int order;
  final int? estimatedMinutes;
  bool isCompleted;
  final List<LearningResource> resources;

  /// The skill this module develops (e.g. "Programming"), used to update skill
  /// progress when the module is completed.
  final String? skill;
  final LearningLevel? level;

  LearningModule copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    List<LearningResource>? resources,
    String? skill,
    LearningLevel? level,
  }) {
    return LearningModule(
      id: id,
      learningPathId: learningPathId,
      title: title ?? this.title,
      description: description ?? this.description,
      order: order,
      estimatedMinutes: estimatedMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      resources: resources ?? this.resources,
      skill: skill ?? this.skill,
      level: level ?? this.level,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'learningPathId': learningPathId,
      'title': title,
      'description': description,
      'order': order,
      'estimatedMinutes': estimatedMinutes,
      'isCompleted': isCompleted,
      'resources': resources.map((r) => r.toJson()).toList(),
      'skill': skill,
      'level': level?.label,
    };
  }

  factory LearningModule.fromJson(Map<String, dynamic> json) {
    return LearningModule(
      id: json['id'] as String,
      learningPathId: json['learningPathId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      order: json['order'] as int? ?? 0,
      estimatedMinutes: json['estimatedMinutes'] as int?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      resources: (json['resources'] as List<dynamic>? ?? const [])
          .map((e) => LearningResource.fromJson(e as Map<String, dynamic>))
          .toList(),
      skill: json['skill'] as String?,
      level: LearningLevel.fromLabel(json['level'] as String?),
    );
  }
}
