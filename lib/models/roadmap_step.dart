/// The category / purpose of a roadmap step. These map to the broad kinds of
/// activity a young person can undertake on a pathway.
enum RoadmapStepCategory {
  foundation('Foundation'),
  education('Education'),
  skill('Skill'),
  experience('Experience'),
  portfolio('Portfolio'),
  opportunity('Opportunity'),
  networking('Networking'),
  application('Application'),
  career('Career');

  const RoadmapStepCategory(this.label);

  final String label;

  static RoadmapStepCategory? fromLabel(String? label) {
    for (final category in values) {
      if (category.label == label) return category;
    }
    return null;
  }
}

/// A single ordered step on a [Roadmap].
///
/// Progress is never stored as a hardcoded percentage; it is derived from the
/// completed steps divided by the total number of steps.
class RoadmapStep {
  RoadmapStep({
    required this.id,
    required this.roadmapId,
    required this.title,
    this.description,
    this.category,
    this.order = 0,
    this.isCompleted = false,
    this.isCurrent = true,
    this.estimatedEffort,
    this.skills = const [],
    this.resources = const [],
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String roadmapId;
  final String title;
  final String? description;
  final RoadmapStepCategory? category;
  final int order;
  bool isCompleted;
  bool isCurrent;
  final String? estimatedEffort;
  final List<String> skills;
  final List<String> resources;
  final DateTime createdAt;
  DateTime? completedAt;

  RoadmapStep copyWith({
    String? title,
    String? description,
    RoadmapStepCategory? category,
    int? order,
    bool? isCompleted,
    bool? isCurrent,
    String? estimatedEffort,
    List<String>? skills,
    List<String>? resources,
    DateTime? completedAt,
  }) {
    return RoadmapStep(
      id: id,
      roadmapId: roadmapId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      order: order ?? this.order,
      isCompleted: isCompleted ?? this.isCompleted,
      isCurrent: isCurrent ?? this.isCurrent,
      estimatedEffort: estimatedEffort ?? this.estimatedEffort,
      skills: skills ?? this.skills,
      resources: resources ?? this.resources,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  static const _catField = 'category';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roadmapId': roadmapId,
      'title': title,
      'description': description,
      _catField: category?.label,
      'order': order,
      'isCompleted': isCompleted,
      'isCurrent': isCurrent,
      'estimatedEffort': estimatedEffort,
      'skills': skills,
      'resources': resources,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory RoadmapStep.fromJson(Map<String, dynamic> json) {
    return RoadmapStep(
      id: json['id'] as String,
      roadmapId: json['roadmapId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      category: RoadmapStepCategory.fromLabel(json[_catField] as String?),
      order: json['order'] as int? ?? 0,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isCurrent: json['isCurrent'] as bool? ?? false,
      estimatedEffort: json['estimatedEffort'] as String?,
      skills: (json['skills'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      resources: (json['resources'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
    );
  }
}
