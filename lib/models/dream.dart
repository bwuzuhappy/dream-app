import 'package:flutter/material.dart';

/// The emotional tone associated with a recorded dream.
///
/// Contains one reusable configuration (label, icon, color) so mood UI is
/// never hardcoded per screen.
enum DreamMood {
  calm('Calm', Icons.spa_outlined, Color(0xFF6C9BFF)),
  happy('Happy', Icons.sentiment_satisfied_alt, Color(0xFFFBBF24)),
  excited('Excited', Icons.auto_awesome, Color(0xFF8B5CF6)),
  confused('Confused', Icons.help_outline, Color(0xFFF59E0B)),
  scared('Scared', Icons.favorite_border, Color(0xFFEF4444)),
  sad('Sad', Icons.cloud_outlined, Color(0xFF818CF8)),
  peaceful('Peaceful', Icons.nights_stay_outlined, Color(0xFF34D399)),
  curious('Curious', Icons.lightbulb_outline, Color(0xFF2DD4BF)),
  nostalgic('Nostalgic', Icons.filter_vintage_outlined, Color(0xFFF472B6)),
  strange('Strange', Icons.auto_fix_high, Color(0xFFA78BFA));

  const DreamMood(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// Looks up a mood by its [label], used when deserializing.
  static DreamMood? fromLabel(String? label) {
    if (label == null) return null;
    for (final mood in values) {
      if (mood.label == label) return mood;
    }
    return null;
  }
}

/// A single recorded dream entry.
class Dream {
  Dream({
    required this.id,
    required this.title,
    required this.description,
    required this.mood,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
  });

  final String id;
  final String title;
  final String description;
  final DreamMood mood;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  Dream copyWith({
    String? id,
    String? title,
    String? description,
    DreamMood? mood,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Dream(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      mood: mood ?? this.mood,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'mood': mood.label,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Dream.fromJson(Map<String, dynamic> json) {
    return Dream(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      mood: DreamMood.fromLabel(json['mood'] as String?) ?? DreamMood.calm,
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Dream &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.mood == mood &&
        _listEquals(other.tags, tags) &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    mood,
    Object.hashAll(tags),
    createdAt,
    updatedAt,
  );

  /// A friendly relative date string, e.g. "Today", "Yesterday", "3 days ago".
  String get relativeDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final difference = today.difference(day).inDays;

    if (difference <= 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference < 7) return '$difference days ago';
    return DateTimeFormat.short(createdAt);
  }

  /// A short preview of the description for list cards.
  String get preview {
    if (description.length <= 90) return description;
    return '${description.substring(0, 90).trimRight()}...';
  }

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// A small set of date formatting helpers.
class DateTimeFormat {
  DateTimeFormat._();

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// e.g. "August 21, 2026"
  static String full(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  /// e.g. "August 21"
  static String short(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}';
  }
}
