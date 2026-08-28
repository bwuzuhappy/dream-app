import 'dart:async';

import '../../models/dream.dart';
import '../../models/dream_analysis.dart';
import '../../models/dream_emotion.dart';
import '../../models/dream_symbol.dart';
import 'ai_service.dart';

/// A deterministic, local-only implementation of [AiService] for development
/// and demonstration purposes.
///
/// IMPORTANT: This is NOT real AI. It detects a small set of keywords and
/// assembles a structured reflection from them. It is provided so the full UI
/// flow can be built, tested and previewed without any external service or API
/// keys. It is intentionally generic and works with arbitrary dream text.
///
/// When production AI is added, replace this class with a backend-backed
/// implementation behind the same [AiService] interface — no UI changes needed.
class MockAiService implements AiService {
  const MockAiService();

  @override
  String get providerName => 'Demo (local)';

  /// Simulates network latency so the loading experience can be previewed.
  static const Duration _simulatedLatency = Duration(milliseconds: 1400);

  @override
  Future<DreamAnalysis> analyzeDream(Dream dream) async {
    // Simulate asynchronous work and network delay without blocking the UI.
    await Future<void>.delayed(_simulatedLatency);

    final text = dream.description.toLowerCase();

    final symbols = _detectSymbols(text);
    final emotions = _detectEmotions(text, dream.mood);
    final themes = _detectThemes(symbols, emotions, text);
    final meanings = _buildMeanings(symbols, themes, dream.title);
    final summary = _buildSummary(symbols, emotions);
    final interpretation = _buildInterpretation(symbols, themes, dream.title);

    return DreamAnalysis(
      id: 'analysis-${DateTime.now().microsecondsSinceEpoch}',
      dreamId: dream.id,
      summary: summary,
      interpretation: interpretation,
      symbols: symbols,
      emotions: emotions,
      themes: themes,
      possibleMeanings: meanings,
      reflectionQuestions: _reflectionQuestions,
      createdAt: DateTime.now(),
    );
  }

  // ---- Symbol detection ----

  List<DreamSymbol> _detectSymbols(String text) {
    final found = <DreamSymbol>[];

    for (final rule in _symbolRules) {
      if (rule.keywords.any(text.contains)) {
        found.add(
          DreamSymbol(
            name: rule.name,
            description: rule.description,
            category: rule.category,
            presence: rule.presence,
            emoji: rule.emoji,
          ),
        );
      }
    }

    // Always surface a couple of entries for a rich result; dedupe by name.
    final names = <String>{};
    final result = <DreamSymbol>[];
    for (final s in found) {
      if (names.add(s.name.toLowerCase())) result.add(s);
    }
    return result;
  }

  static const List<_SymbolRule> _symbolRules = [
    _SymbolRule(
      keywords: ['flying', 'fly', 'soar', 'floating', 'float', 'drift'],
      name: 'Flying',
      description: 'Could be associated with freedom, perspective, ambition, or a sense of escape.',
      category: 'Actions',
      emoji: '🕊',
      presence: SymbolPresence.stronglyPresent,
    ),
    _SymbolRule(
      keywords: ['water', 'ocean', 'sea', 'river', 'lake', 'rain', 'swim'],
      name: 'Water',
      description: 'Could be associated with change, uncertainty, or emotional experiences.',
      category: 'Nature',
      emoji: '🌊',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: ['cloud', 'clouds', 'sky', 'above', 'high'],
      name: 'Clouds / sky',
      description:
          'Could relate to freedom, uncertainty, or a sense of perspective.',
      category: 'Nature',
      emoji: '☁️',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: ['city', 'building', 'street', 'town', 'urban'],
      name: 'City',
      description: 'Could represent exploration, a social environment, or the pace of daily life.',
      category: 'Places',
      emoji: '🏙',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: ['house', 'home', 'room', 'door', 'house'],
      name: 'House / home',
      description:
          'Could reflect a sense of self, security, or familiar routines.',
      category: 'Places',
      emoji: '🏠',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: ['forest', 'tree', 'woods', 'jungle'],
      name: 'Forest / trees',
      description:
          'Could be associated with growth, the unknown, or a journey inward.',
      category: 'Nature',
      emoji: '🌲',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: ['animal', 'dog', 'cat', 'wolf', 'bird', 'horse', 'snake'],
      name: 'Animal',
      description:
          'Could reflect instincts, companionship, or aspects of the self.',
      category: 'Animals',
      emoji: '🐾',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: [
        'run',
        'running',
        'chase',
        'chasing',
        'flee',
        'fleeing',
        'escape',
        'hiding',
      ],
      name: 'Running / escaping',
      description: 'Could represent stress, avoidance, or a desire to move away from something.',
      category: 'Actions',
      emoji: '🏃',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: ['light', 'bright', 'sunshine', 'glow', 'shining'],
      name: 'Light',
      description: 'Could be associated with clarity, hope, or moments of understanding.',
      category: 'Other',
      emoji: '✨',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: ['dark', 'darkness', 'night', 'shadow', 'black'],
      name: 'Darkness',
      description: 'Could reflect the unknown, uncertainty, or parts not yet understood.',
      category: 'Other',
      emoji: '🌑',
      presence: SymbolPresence.subtle,
    ),
    _SymbolRule(
      keywords: ['fall', 'falling', 'falling down'],
      name: 'Falling',
      description:
          'Could relate to a loss of control, letting go, or a transition.',
      category: 'Actions',
      emoji: '🍂',
      presence: SymbolPresence.possiblyPresent,
    ),
    _SymbolRule(
      keywords: ['stair', 'stairs', 'ladder', 'climb', 'climbing'],
      name: 'Climbing / stairs',
      description: 'Could suggest progress, effort, or moving toward a goal.',
      category: 'Actions',
      emoji: '🪜',
      presence: SymbolPresence.subtle,
    ),
  ];

  // ---- Emotion detection ----

  List<DreamEmotion> _detectEmotions(String text, dynamic mood) {
    final results = <DreamEmotion>[];

    const rules = <_EmotionRule>[
      _EmotionRule(
        name: 'Calm',
        keywords: ['calm', 'peace', 'peaceful', 'serene', 'quiet', 'relax'],
        level: EmotionIntensity.pronounced,
        description: 'The dream had a settled, peaceful tone.',
      ),
      _EmotionRule(
        name: 'Joy',
        keywords: ['happy', 'joy', 'laugh', 'joyful', 'delight', 'wonderful'],
        level: EmotionIntensity.strong,
        description: 'A bright, warm feeling ran through the dream.',
      ),
      _EmotionRule(
        name: 'Fear',
        keywords: [
          'scared',
          'fear',
          'afraid',
          'terrified',
          'panic',
          'panic',
          'dread',
        ],
        level: EmotionIntensity.strong,
        description: 'An uneasy, tense feeling was present.',
      ),
      _EmotionRule(
        name: 'Curiosity',
        keywords: [
          'curious',
          'wondered',
          'discover',
          'explore',
          'unknown',
          'new',
        ],
        level: EmotionIntensity.pronounced,
        description: 'You felt drawn to explore the unfamiliar.',
      ),
      _EmotionRule(
        name: 'Confusion',
        keywords: [
          'confused',
          'confusing',
          'lost',
          'strange',
          'unclear',
          'weird',
        ],
        level: EmotionIntensity.mild,
        description: 'Some parts of the dream felt unclear or puzzling.',
      ),
      _EmotionRule(
        name: 'Nostalgia',
        keywords: [
          'nostalg',
          'remember',
          'old',
          'past',
          'childhood',
          'revisit',
        ],
        level: EmotionIntensity.mild,
        description: 'The dream carried a sense of remembering.',
      ),
      _EmotionRule(
        name: 'Excitement',
        keywords: ['excited', 'thrill', 'adventure', 'amazing', 'incredible'],
        level: EmotionIntensity.pronounced,
        description: 'There was an energetic, anticipatory feeling.',
      ),
      _EmotionRule(
        name: 'Sadness',
        keywords: ['sad', 'cry', 'crying', 'sorrow', 'lonely', 'lost', 'alone'],
        level: EmotionIntensity.pronounced,
        description: 'A weight of sadness or longing was present.',
      ),
      _EmotionRule(
        name: 'Wonder',
        keywords: [
          'awe',
          'amazed',
          'beautiful',
          'wonder',
          'magic',
          'magical',
          'surreal',
        ],
        level: EmotionIntensity.pronounced,
        description: 'A sense of awe and fascination stood out.',
      ),
    ];

    for (final rule in rules) {
      if (rule.keywords.any(text.contains)) {
        results.add(
          DreamEmotion(
            name: rule.name,
            intensity: rule.level,
            description: rule.description,
          ),
        );
      }
    }

    // If the explicitly recorded mood is notable but not already captured,
    // surface it too so the emotional landscape reflects the user's choice.
    final moodName = (mood is Object && mood.toString().isNotEmpty)
        ? _moodToEmotion(mood.toString())
        : null;
    if (moodName != null &&
        !results.any((e) => e.name.toLowerCase() == moodName.toLowerCase())) {
      results.add(
        DreamEmotion(
          name: moodName,
          intensity: EmotionIntensity.pronounced,
          description: 'You recorded this feeling when you wrote the dream.',
        ),
      );
    }

    if (results.isEmpty) {
      results.add(
        DreamEmotion(
          name: 'Reflective',
          intensity: EmotionIntensity.mild,
          description: 'The dream invited quiet reflection.',
        ),
      );
    }

    return results;
  }

  String _moodToEmotion(String mood) {
    switch (mood.toLowerCase()) {
      case 'calm':
        return 'Calm';
      case 'happy':
        return 'Joy';
      case 'excited':
        return 'Excitement';
      case 'confused':
        return 'Confusion';
      case 'scared':
        return 'Fear';
      case 'sad':
        return 'Sadness';
      case 'peaceful':
        return 'Peace';
      case 'curious':
        return 'Curiosity';
      case 'nostalgic':
        return 'Nostalgia';
      case 'strange':
        return 'Wonder';
      default:
        return mood;
    }
  }

  // ---- Themes ----

  List<String> _detectThemes(
    List<DreamSymbol> symbols,
    List<DreamEmotion> emotions,
    String text,
  ) {
    final themes = <String>[];

    final symbolNames = symbols.map((s) => s.name.toLowerCase()).toSet();
    if (symbolNames.contains('flying') ||
        symbolNames.contains('climbing / stairs')) {
      themes.add('Freedom');
    }
    if (symbolNames.contains('water') || text.contains('change')) {
      themes.add('Change');
    }
    if (hasEmotion(emotions, 'curiosity') ||
        symbolNames.contains('city') ||
        symbolNames.contains('forest / trees')) {
      themes.add('Exploration');
    }
    if (symbolNames.contains('darkness') ||
        symbolNames.contains('running / escaping') ||
        hasEmotion(emotions, 'confusion')) {
      themes.add('Uncertainty');
    }
    if (hasEmotion(emotions, 'fear') || hasEmotion(emotions, 'sadness')) {
      themes.add('Emotion');
    }
    if (text.contains('friend') ||
        text.contains('family') ||
        text.contains('together') ||
        hasEmotion(emotions, 'joy')) {
      themes.add('Connection');
    }
    if (symbolNames.contains('house / home')) {
      themes.add('Identity');
    }

    if (themes.isEmpty) {
      themes.add('Reflection');
      themes.add('Imagination');
    }
    if (themes.length > 6) {
      return themes.sublist(0, 6);
    }
    return themes;
  }

  bool hasEmotion(List<DreamEmotion> emotions, String name) =>
      emotions.any((e) => e.name.toLowerCase() == name.toLowerCase());

  // ---- Meanings ----

  List<String> _buildMeanings(
    List<DreamSymbol> symbols,
    List<String> themes,
    String title,
  ) {
    final meanings = <String>[];

    final symbolNames = symbols.map((s) => s.name.toLowerCase()).toSet();

    if (symbolNames.contains('flying')) {
      meanings.add(
        'A sense of freedom\n\n'
        'The flying imagery could reflect a wish to feel unburdened, '
        'to gain a new perspective, or to move beyond current limits.',
      );
    }
    if (symbolNames.contains('water')) {
      meanings.add(
        'Going with change\n\n'
        'Water can stand for change or emotional depth. You might be '
        'navigating something that feels fluid right now.',
      );
    }
    if (symbolNames.contains('running / escaping') ||
        symbolNames.contains('falling')) {
      meanings.add(
        'A need for release\n\n'
        'Movement that feels out of control might point to stress or '
        'a desire to step away from pressure.',
      );
    }
    if (symbolNames.contains('city') ||
        symbolNames.contains('forest / trees')) {
      meanings.add(
        'A new direction\n\n'
        'A striking new setting could mirror curiosity about an '
        'unfamiliar path in your life.',
      );
    }
    if (symbolNames.contains('house / home')) {
      meanings.add(
        'Returning to self\n\n'
        'A familiar place could reflect grounding, comfort, or a wish '
        'to reconnect with what matters.',
      );
    }

    // Ensure at least 2 concise meanings.
    if (meanings.length < 2) {
      meanings.add(
        'Personal interpretation\n\n'
        'The vivid details in “$title” may carry meaning only you can '
        'recognise. Sit with the images and see what surfaces.',
      );
    }
    if (meanings.length < 2) {
      meanings.add(
        'A reflective question\n\n'
        'Consider how the overall feeling of the dream shows up in '
        'your waking life.',
      );
    }

    return meanings.length <= 4 ? meanings : meanings.sublist(0, 4);
  }

  String _buildSummary(List<DreamSymbol> symbols, List<DreamEmotion> emotions) {
    final parts = <String>[];
    if (symbols.isNotEmpty) {
      parts.add(symbols.first.name.toLowerCase());
    }
    if (emotions.isNotEmpty) {
      parts.add(
        'a ${emotions.first.intensity.label.toLowerCase()} sense of '
        '${emotions.first.name.toLowerCase()}',
      );
    }
    if (parts.isEmpty) return 'A dream worth reflecting on.';
    return 'A dream shaped by ${parts.join(' and ')}.';
  }

  String _buildInterpretation(
    List<DreamSymbol> symbols,
    List<String> themes,
    String title,
  ) {
    final symbolNames = symbols.map((s) => s.name.toLowerCase()).toSet();
    final themeText = themes.take(2).join(' and ').toLowerCase();

    if (symbolNames.contains('flying') && symbolNames.contains('water')) {
      return '“$title” may explore a desire to rise above circumstances while '
          'carrying deep feelings beneath the surface. The contrast between '
          'openness and emotional depth could reflect a wish to feel free '
          'and at ease with change.';
    }
    if (symbolNames.contains('flying')) {
      return '“$title” may reflect a longing for freedom and a fresh '
          'perspective. Floating or soaring through a scene could point to a '
          'wish to feel unburdened, to see things from a higher vantage, or '
          'to move past limits that feel heavy in waking life.';
    }
    if (symbolNames.contains('water')) {
      return '“$title” may be exploring change and emotional movement. Water '
          'can stand for whatever feels fluid or unsettled right now — yet it '
          'is often a sign of growth rather than a warning.';
    }
    if (symbolNames.contains('running / escaping') ||
        symbolNames.contains('falling')) {
      return '“$title” may reflect a feeling of being pulled along, or a wish '
          'to step away from something demanding. Notice whether the movement '
          'felt freeing or exhausting — either can point toward what your '
          'mind is working through.';
    }
    if (themeText.isNotEmpty) {
      return 'Overall, “$title” may revolve around $themeText. The images do '
          'not carry one fixed meaning; rather, they invite you to consider '
          'what these feelings or places bring up for you.';
    }
    return '“$title” is a dream worth sitting with. Its meaning is personal, '
        'and the images may connect to feelings or ideas you are exploring in '
        'your waking life.';
  }

  static const List<String> _reflectionQuestions = [
    'What part of the dream felt most vivid or memorable?',
    'Did anything in the dream remind you of something happening recently?',
    'How did you feel immediately after waking?',
    'Is there anything in the dream you would like to explore further?',
  ];
}

class _SymbolRule {
  const _SymbolRule({
    required this.keywords,
    required this.name,
    required this.description,
    required this.category,
    required this.emoji,
    required this.presence,
  });

  final List<String> keywords;
  final String name;
  final String description;
  final String category;
  final String emoji;
  final SymbolPresence presence;
}

class _EmotionRule {
  const _EmotionRule({
    required this.name,
    required this.keywords,
    required this.level,
    required this.description,
  });

  final String name;
  final List<String> keywords;
  final EmotionIntensity level;
  final String description;
}
