import 'dream_emotion.dart';
import 'dream_symbol.dart';

/// The full set of interpretive content for a single dream.
///
/// All textual content is framed as reflective possibility, never as fact,
/// prediction or professional advice.
class DreamAnalysis {
  DreamAnalysis({
    required this.id,
    required this.dreamId,
    required this.summary,
    required this.interpretation,
    required this.symbols,
    required this.emotions,
    required this.themes,
    required this.possibleMeanings,
    required this.reflectionQuestions,
    required this.createdAt,
  });

  final String id;
  final String dreamId;

  /// A short one-line summary of the dream's tone.
  final String summary;

  /// The main interpretation text (reflective, non-diagnostic).
  final String interpretation;

  final List<DreamSymbol> symbols;
  final List<DreamEmotion> emotions;
  final List<String> themes;

  /// 2–4 concise possible meanings, each framed as a possibility.
  final List<String> possibleMeanings;

  /// Open questions that encourage journaling rather than definitive meaning.
  final List<String> reflectionQuestions;

  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dreamId': dreamId,
      'summary': summary,
      'interpretation': interpretation,
      'symbols': symbols.map((s) => s.toJson()).toList(),
      'emotions': emotions.map((e) => e.toJson()).toList(),
      'themes': themes,
      'possibleMeanings': possibleMeanings,
      'reflectionQuestions': reflectionQuestions,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DreamAnalysis.fromJson(Map<String, dynamic> json) {
    return DreamAnalysis(
      id: json['id'] as String? ?? '',
      dreamId: json['dreamId'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      interpretation: json['interpretation'] as String? ?? '',
      symbols: (json['symbols'] as List<dynamic>? ?? const [])
          .map((e) => DreamSymbol.fromJson(e as Map<String, dynamic>))
          .toList(),
      emotions: (json['emotions'] as List<dynamic>? ?? const [])
          .map((e) => DreamEmotion.fromJson(e as Map<String, dynamic>))
          .toList(),
      themes: (json['themes'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      possibleMeanings: (json['possibleMeanings'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      reflectionQuestions:
          (json['reflectionQuestions'] as List<dynamic>? ?? const [])
              .map((e) => e as String)
              .toList(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DreamAnalysis &&
        other.id == id &&
        other.dreamId == dreamId &&
        other.summary == summary &&
        other.interpretation == interpretation &&
        _listEquals(other.symbols, symbols) &&
        _listEquals(other.emotions, emotions) &&
        _stringListEquals(other.themes, themes) &&
        _stringListEquals(other.possibleMeanings, possibleMeanings) &&
        _stringListEquals(other.reflectionQuestions, reflectionQuestions) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    dreamId,
    summary,
    interpretation,
    Object.hashAll(symbols),
    Object.hashAll(emotions),
    Object.hashAll(themes),
    Object.hashAll(possibleMeanings),
    Object.hashAll(reflectionQuestions),
    createdAt,
  );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _stringListEquals(List<String> a, List<String> b) =>
      _listEquals(a, b);
}
