/// A possible education pathway suggestion for a dream.
///
/// These are pathway suggestions based on common routes — not claims that a
/// specific qualification is universally mandatory. They are meant to help the
/// user discover options.
class EducationPath {
  EducationPath({
    required this.title,
    this.description,
    this.level,
    this.field,
    this.required = false,
  });

  final String title;
  final String? description;
  final String? level;
  final String? field;

  /// Whether this suggests a qualification is effectively required. Defaults
  /// to false; we avoid claiming any qualification is mandatory unless it is
  /// verified against reliable data later.
  final bool required;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'level': level,
      'field': field,
      'required': required,
    };
  }

  factory EducationPath.fromJson(Map<String, dynamic> json) {
    return EducationPath(
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      level: json['level'] as String?,
      field: json['field'] as String?,
      required: json['required'] as bool? ?? false,
    );
  }
}
