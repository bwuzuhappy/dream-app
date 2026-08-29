import 'enums.dart';

/// A milestone on a dream's roadmap.
///
/// Progress is derived from these goals — never hardcoded.
class Goal {
  Goal({
    required this.id,
    required this.dreamId,
    required this.title,
    this.description,
    this.category,
    this.isCompleted = false,
    this.order = 0,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String dreamId;
  final String title;
  final String? description;
  final GoalCategory? category;
  bool isCompleted;
  final int order;
  final DateTime createdAt;
  DateTime? completedAt;

  Goal copyWith({
    String? title,
    String? description,
    GoalCategory? category,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return Goal(
      id: id,
      dreamId: dreamId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      order: order,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  static const _catField = 'category';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dreamId': dreamId,
      'title': title,
      'description': description,
      _catField: category?.label,
      'isCompleted': isCompleted,
      'order': order,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'] as String,
      dreamId: json['dreamId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      category: GoalCategory.fromLabel(json[_catField] as String?),
      isCompleted: json['isCompleted'] as bool? ?? false,
      order: json['order'] as int? ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
    );
  }
}
