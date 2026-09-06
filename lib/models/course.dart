/// The delivery format of a [Course].
enum CourseFormat {
  online('Online'),
  inPerson('In Person'),
  hybrid('Hybrid'),
  selfPaced('Self-paced'),
  instructorLed('Instructor-led');

  const CourseFormat(this.label);

  final String label;

  static CourseFormat? fromLabel(String? label) {
    for (final format in values) {
      if (format.label == label) return format;
    }
    return null;
  }
}

/// The target difficulty level of a course or learning resource.
enum LearningLevel {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const LearningLevel(this.label);

  final String label;

  static LearningLevel? fromLabel(String? label) {
    for (final level in values) {
      if (level.label == label) return level;
    }
    return null;
  }
}

/// A course the user could take to build knowledge and skills toward their
/// dream.
///
/// Courses come from the local development dataset for now, but the source is
/// behind a repository so it can later be replaced by a backend / course
/// provider API. A course is only marked free when the data explicitly says so.
class Course {
  const Course({
    required this.id,
    required this.title,
    this.provider,
    this.description,
    this.category,
    this.skill,
    this.level,
    this.duration,
    this.format,
    this.isFree = false,
    this.url,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String? provider;
  final String? description;
  final String? category;
  final String? skill;
  final LearningLevel? level;
  final String? duration;
  final CourseFormat? format;
  final bool isFree;
  final String? url;
  final String? imageUrl;

  /// Whether a verified link is present to open. We never show an invalid link.
  bool get hasUrl => url != null && url!.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'provider': provider,
      'description': description,
      'category': category,
      'skill': skill,
      'level': level?.label,
      'duration': duration,
      'format': format?.label,
      'isFree': isFree,
      'url': url,
      'imageUrl': imageUrl,
    };
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      provider: json['provider'] as String?,
      description: json['description'] as String?,
      category: json['category'] as String?,
      skill: json['skill'] as String?,
      level: LearningLevel.fromLabel(json['level'] as String?),
      duration: json['duration'] as String?,
      format: CourseFormat.fromLabel(json['format'] as String?),
      isFree: json['isFree'] as bool? ?? false,
      url: json['url'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }
}
