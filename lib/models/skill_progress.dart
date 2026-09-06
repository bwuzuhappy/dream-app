/// How far along the user is in developing a skill.
///
/// The progression is deliberately ordered to respect the distinction between
/// learning and *demonstrating*. Completing learning modules can only advance a
/// skill to [learning]. Reaching [practicing] / [building] requires hands-on
/// work (e.g. projects), and [demonstrated] reflects evidence of work — a claim
/// the user must self-assess, never something derived automatically from
/// completing a course.
enum SkillStatus {
  notStarted('Not Started', 0),
  learning('Learning', 1),
  practicing('Practicing', 2),
  building('Building', 3),
  demonstrated('Demonstrated', 4);

  const SkillStatus(this.label, this.level);

  final String label;

  /// Ordering weight; higher means further along the journey.
  final int level;

  static SkillStatus fromLevel(int level) {
    if (level >= 4) return SkillStatus.demonstrated;
    if (level == 3) return SkillStatus.building;
    if (level == 2) return SkillStatus.practicing;
    if (level == 1) return SkillStatus.learning;
    return SkillStatus.notStarted;
  }

  static SkillStatus? fromLabel(String? label) {
    for (final status in values) {
      if (status.label == label) return status;
    }
    return null;
  }
}

/// The user's tracked progress for a skill.
///
/// Combines the skill identity with the user's self-managed [status] and a
/// 0–100 [progress] value. Progress is user-reported and should never be
/// presented as an objective measure of proficiency.
class SkillProgress {
  SkillProgress({
    required this.skillId,
    required this.skillName,
    this.status = SkillStatus.notStarted,
    this.progress = 0,
    this.updatedAt,
  });

  final String skillId;
  final String skillName;
  SkillStatus status;

  /// User-reported progress 0–100. Clamped to the valid range.
  int progress;
  DateTime? updatedAt;

  bool get isStarted => status != SkillStatus.notStarted;

  double get progressPercent => (progress.clamp(0, 100)).toDouble();

  void setProgress(int value) {
    progress = value.clamp(0, 100);
    updatedAt = DateTime.now();
  }

  void setStatus(SkillStatus value) {
    status = value;
    updatedAt = DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'skillId': skillId,
      'skillName': skillName,
      'status': status.name,
      'progress': progress,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory SkillProgress.fromJson(Map<String, dynamic> json) {
    return SkillProgress(
      skillId: json['skillId'] as String? ?? json['skillName'] as String? ?? '',
      skillName: json['skillName'] as String? ?? '',
      status: SkillStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => SkillStatus.notStarted,
      ),
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'] as String),
    );
  }
}
