import 'course.dart';

/// The kind of a [LearningResource].
enum LearningResourceType {
  course('Course'),
  article('Article'),
  video('Video'),
  book('Book'),
  documentation('Documentation'),
  practice('Practice'),
  project('Project');

  const LearningResourceType(this.label);

  final String label;

  static LearningResourceType? fromLabel(String? label) {
    for (final type in values) {
      if (type.label == label) return type;
    }
    return null;
  }
}

/// A learning resource (course, article, video, book, …) attached to a learning
/// module.
///
/// For this batch resources come from local sample data only. We never add
/// unverified links, and a resource is only marked free when the data says so.
class LearningResource {
  const LearningResource({
    required this.id,
    required this.title,
    this.type,
    this.provider,
    this.description,
    this.level,
    this.url,
    this.isFree = false,
  });

  final String id;
  final String title;
  final LearningResourceType? type;
  final String? provider;
  final String? description;
  final LearningLevel? level;
  final String? url;
  final bool isFree;

  /// Whether a verified link is present to open. Never show an invalid link.
  bool get hasUrl => url != null && url!.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type?.label,
      'provider': provider,
      'description': description,
      'level': level?.label,
      'url': url,
      'isFree': isFree,
    };
  }

  factory LearningResource.fromJson(Map<String, dynamic> json) {
    return LearningResource(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      type: LearningResourceType.fromLabel(json['type'] as String?),
      provider: json['provider'] as String?,
      description: json['description'] as String?,
      level: LearningLevel.fromLabel(json['level'] as String?),
      url: json['url'] as String?,
      isFree: json['isFree'] as bool? ?? false,
    );
  }
}
