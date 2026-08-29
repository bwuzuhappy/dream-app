import 'package:flutter/material.dart';

/// Shared enums used across the Dream app (a real-life ambition platform).
///
/// These vocabularies are kept in one place so screens, models and the future
/// Dream Engine all reference the same values by their stable [label].

/// Where the young person is in their education journey.
enum EducationLevel {
  secondarySchool('Secondary School'),
  highSchool('High School'),
  university('University'),
  college('College'),
  vocationalTraining('Vocational Training'),
  graduate('Graduate'),
  notStudying('Not currently studying');

  const EducationLevel(this.label);

  final String label;

  static EducationLevel? fromLabel(String? label) {
    for (final level in values) {
      if (level.label == label) return level;
    }
    return null;
  }
}

/// Broad category of the person's dream / ambition.
enum DreamCategory {
  technology('Technology', '💻'),
  medicineHealth('Medicine & Health', '🩺'),
  engineering('Engineering', '⚙️'),
  business('Business', '💼'),
  science('Science', '🔬'),
  artsMedia('Arts & Media', '🎬'),
  sports('Sports', '⚽'),
  education('Education', '🎓'),
  law('Law', '⚖️'),
  finance('Finance', '📈'),
  agriculture('Agriculture', '🌾'),
  publicService('Public Service', '🏛️'),
  skilledTrades('Skilled Trades', '🛠️'),
  other('Other', '✨');

  const DreamCategory(this.label, this.emoji);

  final String label;
  final String emoji;

  static DreamCategory? fromLabel(String? label) {
    for (final category in values) {
      if (category.label == label) return category;
    }
    return null;
  }
}

/// Current position of the user relative to their dream.
enum CurrentStage {
  exploring('Just exploring'),
  knowWhatIWant('I know what I want'),
  learning('I\'m learning'),
  buildingSkills('I\'m building skills'),
  lookingForOpportunities('I\'m looking for opportunities'),
  pursuing('I\'m already pursuing it');

  const CurrentStage(this.label);

  final String label;

  static CurrentStage? fromLabel(String? label) {
    for (final stage in values) {
      if (stage.label == label) return stage;
    }
    return null;
  }
}

/// A challenge / obstacle a user may be facing (multi-select).
enum DreamChallenge {
  dontKnowWhereToStart('I don\'t know where to start'),
  needEducation('I need education'),
  needMoney('I need money'),
  needSkills('I need skills'),
  needExperience('I need experience'),
  dontKnowOpportunities('I don\'t know about opportunities'),
  needMentorship('I need mentorship'),
  noConnections('I don\'t have connections'),
  needConfidence('I need confidence'),
  unsureCareer('I\'m not sure what career fits me'),
  other('Other');

  const DreamChallenge(this.label);

  final String label;

  static DreamChallenge? fromLabel(String? label) {
    for (final challenge in values) {
      if (challenge.label == label) return challenge;
    }
    return null;
  }
}

/// Category for milestone / goal items on a dream roadmap.
enum GoalCategory {
  education('Education', Icons.school_outlined),
  skill('Skill', Icons.lightbulb_outline),
  experience('Experience', Icons.work_outline),
  opportunity('Opportunity', Icons.explore_outlined),
  portfolio('Portfolio', Icons.folder_outlined),
  networking('Networking', Icons.people_outline),
  career('Career', Icons.rocket_launch_outlined);

  const GoalCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static GoalCategory? fromLabel(String? label) {
    for (final category in values) {
      if (category.label == label) return category;
    }
    return null;
  }
}
