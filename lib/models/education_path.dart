/// A possible education pathway suggestion for a dream.
///
/// These are pathway suggestions based on common routes — not claims that a
/// specific qualification is universally mandatory. They are meant to help the
/// user discover options.
class EducationPath {
  EducationPath({
    required this.title,
    this.id,
    this.description,
    this.level,
    this.field,
    this.duration,
    this.required = false,
  });

  /// Stable identifier; generated when absent.
  final String? id;
  final String title;
  final String? description;
  final String? level;

  /// Broad area / field of study (display data).
  final String? field;

  /// Useful, human-friendly duration display (e.g. "3–4 years"). Not
  /// universally identical everywhere, so kept as display data.
  final String? duration;

  /// Whether this suggests a qualification is effectively required. Defaults
  /// to false; we avoid claiming any qualification is mandatory unless it is
  /// verified against reliable data later.
  final bool required;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'level': level,
      'field': field,
      'duration': duration,
      'required': required,
    };
  }

  factory EducationPath.fromJson(Map<String, dynamic> json) {
    return EducationPath(
      id: json['id'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      level: json['level'] as String?,
      field: json['field'] as String?,
      duration: json['duration'] as String?,
      required: json['required'] as bool? ?? false,
    );
  }
}
