import 'package:flutter/material.dart';

/// How strongly a symbol appears to be present in a dream.
///
/// Qualitative rather than a numeric percentage so we never imply scientific
/// certainty.
enum SymbolPresence {
  subtle('Subtle'),
  possiblyPresent('Possibly present'),
  stronglyPresent('Strongly present');

  const SymbolPresence(this.label);

  final String label;

  static SymbolPresence fromLabel(String? label) {
    for (final presence in values) {
      if (presence.label == label) return presence;
    }
    return SymbolPresence.subtle;
  }
}

/// A symbol that appeared within a dream, with a reflective possible meaning.
///
/// Symbols are never assigned one universal meaning; descriptions use
/// suggestive language such as "could represent..." or "commonly associated
/// with...".
class DreamSymbol {
  DreamSymbol({
    required this.name,
    required this.description,
    required this.category,
    this.presence = SymbolPresence.possiblyPresent,
    this.emoji = '',
  });

  final String name;
  final String description;

  /// Categorisation of the symbol, e.g. Nature, Places, People, Objects,
  /// Animals, Actions, Other.
  final String category;

  final SymbolPresence presence;

  /// An emoji used purely for decoration; never treated as semantic meaning.
  final String emoji;

  IconData get icon {
    switch (category.toLowerCase()) {
      case 'nature':
      case 'animals':
        return Icons.park_outlined;
      case 'places':
        return Icons.place_outlined;
      case 'people':
        return Icons.person_outline;
      case 'objects':
        return Icons.category_outlined;
      case 'actions':
        return Icons.directions_run;
      default:
        return Icons.auto_awesome;
    }
  }

  /// A friendly visibility copy, e.g. "Icons" never; see [presence].
  String get presenceLabel => presence.label;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'presence': presence.label,
      'emoji': emoji,
    };
  }

  factory DreamSymbol.fromJson(Map<String, dynamic> json) {
    return DreamSymbol(
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      presence: SymbolPresence.fromLabel(json['presence'] as String?),
      emoji: json['emoji'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DreamSymbol &&
        other.name == name &&
        other.description == description &&
        other.category == category &&
        other.presence == presence &&
        other.emoji == emoji;
  }

  @override
  int get hashCode => Object.hash(name, description, category, presence, emoji);
}
