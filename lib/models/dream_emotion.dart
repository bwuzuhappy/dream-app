import 'package:flutter/material.dart';

/// Intensity of an emotion detected in a dream analysis.
///
/// Represented qualitatively rather than as a percentage to avoid implying
/// scientific certainty.
enum EmotionIntensity {
  subtle('Subtle'),
  mild('Mild'),
  pronounced('Pronounced'),
  strong('Strong');

  const EmotionIntensity(this.label);

  final String label;

  static EmotionIntensity fromLabel(String? label) {
    for (final level in values) {
      if (level.label == label) return level;
    }
    return EmotionIntensity.subtle;
  }
}

/// A single emotion identified within a dream.
///
/// Holds a name, a qualitative intensity and a short description. This is a
/// reflective observation, never a clinical or diagnostic claim.
class DreamEmotion {
  DreamEmotion({
    required this.name,
    required this.intensity,
    required this.description,
  });

  final String name;
  final EmotionIntensity intensity;
  final String description;

  /// Optional visual accent used by the UI (color + icon).
  Color get color {
    switch (name.toLowerCase()) {
      case 'calm':
      case 'peace':
      case 'peaceful':
        return const Color(0xFF34D399);
      case 'joy':
      case 'happy':
      case 'excitement':
        return const Color(0xFFFBBF24);
      case 'fear':
      case 'anxiety':
      case 'sadness':
        return const Color(0xFF818CF8);
      case 'curiosity':
      case 'wonder':
        return const Color(0xFF2DD4BF);
      case 'confusion':
        return const Color(0xFFF59E0B);
      case 'nostalgia':
        return const Color(0xFFF472B6);
      case 'surprise':
        return const Color(0xFFA78BFA);
      default:
        return const Color(0xFF6C9BFF);
    }
  }

  IconData get icon {
    switch (name.toLowerCase()) {
      case 'calm':
      case 'peace':
      case 'peaceful':
        return Icons.spa_outlined;
      case 'joy':
      case 'happy':
        return Icons.sentiment_satisfied_alt;
      case 'excitement':
        return Icons.auto_awesome;
      case 'fear':
      case 'anxiety':
        return Icons.sentiment_very_dissatisfied;
      case 'curiosity':
      case 'wonder':
        return Icons.psychology_outlined;
      case 'confusion':
        return Icons.help_outline;
      case 'nostalgia':
        return Icons.filter_vintage_outlined;
      case 'sadness':
        return Icons.sentiment_dissatisfied;
      default:
        return Icons.emoji_emotions_outlined;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'intensity': intensity.label,
      'description': description,
    };
  }

  factory DreamEmotion.fromJson(Map<String, dynamic> json) {
    return DreamEmotion(
      name: json['name'] as String? ?? '',
      intensity: EmotionIntensity.fromLabel(json['intensity'] as String?),
      description: json['description'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DreamEmotion &&
        other.name == name &&
        other.intensity == intensity &&
        other.description == description;
  }

  @override
  int get hashCode => Object.hash(name, intensity, description);
}
