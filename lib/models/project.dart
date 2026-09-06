/// Stage of a project in the user's portfolio.
enum ProjectStatus {
  idea('Idea', 0),
  planning('Planning', 1),
  inProgress('In Progress', 2),
  completed('Completed', 3),
  archived('Archived', 4);

  const ProjectStatus(this.label, this.level);

  final String label;

  /// Ordering weight; higher = further along.
  final int level;

  static ProjectStatus fromLabel(String? label) {
    for (final status in values) {
      if (status.label == label) return status;
    }
    return ProjectStatus.idea;
  }
}

/// A piece of work the user has built, captured as evidence of skills.
///
/// Projects are the primary evidence behind a portfolio. Completing a project
/// contributes to the *practicing* / *building* journey of the skills it uses —
/// it never automatically proves mastery.
class Project {
  Project({
    required this.id,
    required this.title,
    this.description,
    this.skills = const [],
    this.status = ProjectStatus.idea,
    this.url,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  String title;
  String? description;

  /// Skill names used / demonstrated by this project.
  List<String> skills;
  ProjectStatus status;
  String? url;
  DateTime? createdAt;
  DateTime? updatedAt;

  bool get isFeatured => false;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'skills': skills,
      'status': status.name,
      'url': url,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      skills: (json['skills'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      status: ProjectStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => ProjectStatus.idea,
      ),
      url: json['url'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'] as String),
    );
  }
}
