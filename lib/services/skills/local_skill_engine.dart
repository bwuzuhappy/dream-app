import '../../models/dream.dart';
import '../../models/enums.dart';
import '../../models/roadmap.dart';
import '../../models/skill.dart';
import 'skill_engine.dart';

/// Local, rule-based [SkillEngine].
///
/// Provides a fuller set of category skills than the roadmap template does, and
/// merges in any additional skills surfaced from the user's personalized
/// roadmap steps. Suggestions only — never a claim of proficiency.
class LocalSkillEngine implements SkillEngine {
  @override
  List<Skill> getRequiredSkills(DreamCategory? category) {
    switch (category) {
      case DreamCategory.technology:
        return [
          Skill(name: 'Programming', category: SkillCategory.technical, importance: 5),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 5),
          Skill(name: 'Version Control', category: SkillCategory.digital, importance: 4),
          Skill(name: 'Databases', category: SkillCategory.technical, importance: 3),
          Skill(name: 'Maths & Logic', category: SkillCategory.academic, importance: 4),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Teamwork', category: SkillCategory.leadership, importance: 3),
        ];
      case DreamCategory.medicineHealth:
        return [
          Skill(name: 'Biology', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Chemistry', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Anatomy & Physiology', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Research', category: SkillCategory.research, importance: 4),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Empathy', category: SkillCategory.professional, importance: 4),
          Skill(name: 'Study Habits', category: SkillCategory.academic, importance: 4),
        ];
      case DreamCategory.engineering:
        return [
          Skill(name: 'Mathematics', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Physics', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 5),
          Skill(name: 'Design', category: SkillCategory.creative, importance: 4),
          Skill(name: 'Teamwork', category: SkillCategory.leadership, importance: 4),
          Skill(name: 'Technical Drawing', category: SkillCategory.technical, importance: 3),
        ];
      case DreamCategory.business:
        return [
          Skill(name: 'Business Fundamentals', category: SkillCategory.business, importance: 5),
          Skill(name: 'Finance', category: SkillCategory.business, importance: 4),
          Skill(name: 'Marketing', category: SkillCategory.business, importance: 4),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 5),
          Skill(name: 'Leadership', category: SkillCategory.leadership, importance: 4),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 3),
        ];
      case DreamCategory.artsMedia:
        return [
          Skill(name: 'Creative Skills', category: SkillCategory.creative, importance: 5),
          Skill(name: 'Storytelling', category: SkillCategory.creative, importance: 4),
          Skill(name: 'Portfolio Presentation', category: SkillCategory.creative, importance: 4),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Collaboration', category: SkillCategory.leadership, importance: 4),
        ];
      case DreamCategory.sports:
        return [
          Skill(name: 'Sport Fundamentals', category: SkillCategory.technical, importance: 5),
          Skill(name: 'Physical Conditioning', category: SkillCategory.technical, importance: 5),
          Skill(name: 'Discipline', category: SkillCategory.professional, importance: 5),
          Skill(name: 'Teamwork', category: SkillCategory.leadership, importance: 4),
          Skill(name: 'Goal Setting', category: SkillCategory.professional, importance: 4),
        ];
      case DreamCategory.science:
        return [
          Skill(name: 'Mathematics', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Research', category: SkillCategory.research, importance: 5),
          Skill(name: 'Scientific Writing', category: SkillCategory.academic, importance: 4),
          Skill(name: 'Critical Thinking', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Data Analysis', category: SkillCategory.digital, importance: 4),
        ];
      case DreamCategory.education:
        return [
          Skill(name: 'Teaching & Instruction', category: SkillCategory.communication, importance: 5),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 5),
          Skill(name: 'Research', category: SkillCategory.research, importance: 4),
          Skill(name: 'Empathy', category: SkillCategory.professional, importance: 4),
          Skill(name: 'Curriculum Design', category: SkillCategory.creative, importance: 3),
        ];
      case DreamCategory.law:
        return [
          Skill(name: 'Reading & Comprehension', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Critical Thinking', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Legal Writing', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Public Speaking', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Research', category: SkillCategory.research, importance: 4),
        ];
      case DreamCategory.finance:
        return [
          Skill(name: 'Mathematics', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Financial Analysis', category: SkillCategory.business, importance: 5),
          Skill(name: 'Data Analysis', category: SkillCategory.digital, importance: 4),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Attention to Detail', category: SkillCategory.professional, importance: 4),
        ];
      case DreamCategory.agriculture:
        return [
          Skill(name: 'Practical Farming', category: SkillCategory.practical, importance: 5),
          Skill(name: 'Biology', category: SkillCategory.academic, importance: 4),
          Skill(name: 'Business Fundamentals', category: SkillCategory.business, importance: 4),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 4),
          Skill(name: 'Data Analysis', category: SkillCategory.digital, importance: 3),
        ];
      case DreamCategory.publicService:
        return [
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 5),
          Skill(name: 'Leadership', category: SkillCategory.leadership, importance: 4),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 4),
          Skill(name: 'Ethics & Integrity', category: SkillCategory.professional, importance: 4),
          Skill(name: 'Research', category: SkillCategory.research, importance: 3),
        ];
      case DreamCategory.skilledTrades:
        return [
          Skill(name: 'Hands-On Craft', category: SkillCategory.practical, importance: 5),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 4),
          Skill(name: 'Safety Awareness', category: SkillCategory.professional, importance: 5),
          Skill(name: 'Mathematics', category: SkillCategory.academic, importance: 3),
          Skill(name: 'Business Fundamentals', category: SkillCategory.business, importance: 3),
        ];
      default:
        return [
          Skill(name: 'Research', category: SkillCategory.research, importance: 4),
          Skill(name: 'Self-Management', category: SkillCategory.professional, importance: 4),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 4),
          Skill(name: 'Networking', category: SkillCategory.professional, importance: 3),
        ];
    }
  }

  @override
  List<Skill> getRecommendedSkills(Dream dream, Roadmap? roadmap) {
    final byName = <String, Skill>{};
    for (final skill in getRequiredSkills(dream.category)) {
      byName[skill.name] = skill;
    }

    final stepSkills = roadmap?.steps.expand((s) => s.skills).toList() ?? const [];
    for (final name in stepSkills) {
      if (!byName.containsKey(name)) {
        byName[name] = Skill(name: name, category: SkillCategory.professional);
      }
    }

    final skills = byName.values.toList();
    skills.sort((a, b) => (b.importance ?? 0).compareTo(a.importance ?? 0));
    return skills;
  }
}
