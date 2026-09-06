/// A personal achievement the user has earned, shown in their portfolio.
///
/// Achievements are user-entered evidence (awards, recognition, completed
/// milestones) and always require confirmation before removal.
class Achievement {
  Achievement({
    required this.id,
    required this.title,
    this.description,
    this.url,
    this.date,
    this.createdAt,
  });

  final String id;
  String title;
  String? description;
  String? url;
  DateTime? date;
  DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'url': url,
      'date': date?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      url: json['url'] as String?,
      date: json['date'] == null
          ? null
          : DateTime.tryParse(json['date'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'] as String),
    );
  }
}
