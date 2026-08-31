/// Broad grouping of a skill that supports a dream pathway.
enum SkillCategory {
  technical('Technical'),
  academic('Academic'),
  communication('Communication'),
  leadership('Leadership'),
  creative('Creative'),
  business('Business'),
  digital('Digital'),
  professional('Professional');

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
    required this.name,
    this.description,
    this.category,
    this.importance,
  });

  final String name;
  final String? description;
  final SkillCategory? category;
  final int? importance;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category?.label,
      'importance': importance,
    };
  }

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      category: SkillCategory.fromLabel(json['category'] as String?),
      importance: json['importance'] as int?,
    );
  }
}
