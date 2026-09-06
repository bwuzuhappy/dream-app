import 'skill_progress.dart';

/// Relative importance of a skill for a specific dream pathway.
enum SkillImportance {
  low('Low', 1),
  useful('Useful', 2),
  important('Important', 3),
  core('Core', 4);

  const SkillImportance(this.label, this.level);

  final String label;

  /// Numeric weight used for sorting / weighting (higher = more important).
  final int level;

  static SkillImportance fromLevel(int level) {
    if (level >= 4) return SkillImportance.core;
    if (level == 3) return SkillImportance.important;
    if (level == 2) return SkillImportance.useful;
    return SkillImportance.low;
  }

  static SkillImportance? fromLabel(String? label) {
    for (final value in values) {
      if (value.label == label) return value;
    }
    return null;
  }
}

/// Broad grouping of a skill that supports a dream pathway.
enum SkillCategory {
  technical('Technical'),
  academic('Academic'),
  communication('Communication'),
  leadership('Leadership'),
  creative('Creative'),
  business('Business'),
  digital('Digital'),
  professional('Professional'),
  research('Research'),
  practical('Practical');

  const SkillCategory(this.label);

  final String label;

  static SkillCategory? fromLabel(String? label) {
    for (final category in values) {
      if (category.label == label) return category;
    }
    return null;
  }
}

/// A skill relevant to a dream roadmap, with an optional importance level.
///
/// These are pathway suggestions to guide the user — not a claim that a skill
/// is universally mandatory.
class Skill {
  Skill({
    String? id,
    required this.name,
    this.description,
    this.category,
    this.importance,
    this.progress = 0,
    this.status = SkillStatus.notStarted,
  }) : id = id ?? name;

  /// Stable identifier; defaults to the skill [name].
  final String id;
  final String name;
  final String? description;
  final SkillCategory? category;

  /// Importance weight (1–5) used to visually weight the skill. May be null for
  /// skills discovered from roadmap steps rather than the base template.
  final int? importance;

  /// Learning progress for this skill (0.0–1.0), derived from completed
  /// learning modules that target the skill. This is "learning started /
  /// progress" — never a claim of proficiency. Defaults to 0.
  double progress;

  /// The user's current state of development for this skill (how far they have
  /// journeyed). Defaults to [SkillStatus.notStarted]. See [SkillStatus] for
  /// the careful distinction between learning and demonstrated.
  SkillStatus status;

  /// The [SkillImportance] represented by the numeric [importance] (null-safe).
  SkillImportance get importanceLevel =>
      SkillImportance.fromLevel(importance ?? 0);

  double get progressPercent => (progress.clamp(0.0, 1.0)) * 100;

  bool get isStarted => status != SkillStatus.notStarted;

  Skill copyWith({double? progress, SkillStatus? status}) {
    return Skill(
      id: id,
      name: name,
      description: description,
      category: category,
      importance: importance,
      progress: progress ?? this.progress,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category?.label,
      'importance': importance,
      'progress': progress,
      'status': status.name,
    };
  }

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      category: SkillCategory.fromLabel(json['category'] as String?),
      importance: json['importance'] as int?,
      progress: (json['progress'] as num?)?.toDouble() ?? 0,
      status: SkillStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => SkillStatus.notStarted,
      ),
    );
  }
}
