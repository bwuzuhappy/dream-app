import '../../models/enums.dart';

/// Suggests relevant next-project ideas based on the user's dream category.
///
/// Ideas are category-aligned, safe and non-exploitative suggestions — guidance
/// only, never an instruction or a claim of guaranteed success.
class ProjectRecommendationService {
  const ProjectRecommendationService();

  /// Up to [limit] project ideas for a category.
  List<RecommendedProject> recommend(DreamCategory? category, {int limit = 3}) {
    final ideas = _ideasFor(category);
    return ideas.take(limit).toList();
  }

  List<RecommendedProject> _ideasFor(DreamCategory? category) {
    switch (category) {
      case DreamCategory.technology:
        return const [
          RecommendedProject(
            title: 'Build a small app',
            description:
                'Create a simple app that solves a problem you face. Start '
                'small and ship something that works.',
            skills: ['Programming', 'Problem Solving'],
          ),
          RecommendedProject(
            title: 'Contribute to a project',
            description:
                'Pick an open project and make a first, small contribution to '
                'build real collaboration experience.',
            skills: ['Version Control', 'Teamwork'],
          ),
          RecommendedProject(
            title: 'Teach a beginner',
            description:
                'Write a short guide explaining something you just learned. '
                'Teaching is a powerful way to cement skills.',
            skills: ['Communication', 'Programming'],
          ),
        ];
      case DreamCategory.medicineHealth:
        return const [
          RecommendedProject(
            title: 'Health awareness campaign',
            description:
                'Research a health topic that matters in your community and '
                'present clear, accurate information.',
            skills: ['Research', 'Communication'],
          ),
          RecommendedProject(
            title: 'First-aid / safety notes',
            description:
                'Compile an easy-to-share guide on a practical health or '
                'safety topic you have learned about.',
            skills: ['Study Habits', 'Communication'],
          ),
        ];
      case DreamCategory.business:
        return const [
          RecommendedProject(
            title: 'Mini business plan',
            description:
                'Draft a simple one-page plan for a small idea you care about.',
            skills: ['Business Fundamentals', 'Marketing'],
          ),
          RecommendedProject(
            title: 'Local market snapshot',
            description:
                'Talk to people and capture simple findings about a local need '
                'or market — hands-on research.',
            skills: ['Research', 'Communication'],
          ),
        ];
      case DreamCategory.artsMedia:
        return const [
          RecommendedProject(
            title: 'Create a sample piece',
            description:
                'Produce one piece of work in your medium — a story, a sketch, '
                'a short video — to start your portfolio.',
            skills: ['Creative Skills', 'Portfolio Presentation'],
          ),
          RecommendedProject(
            title: 'Reinterpret an existing work',
            description:
                'Take an existing piece and create your own version, showing '
                'your style and technique.',
            skills: ['Storytelling', 'Creative Skills'],
          ),
        ];
      case DreamCategory.science:
        return const [
          RecommendedProject(
            title: 'Run a simple observation',
            description:
                'Design and run a small, safe observation or experiment and '
                'record what you find.',
            skills: ['Research', 'Data Analysis'],
          ),
          RecommendedProject(
            title: 'Write up a finding',
            description:
                'Summarise a question you explored with clear notes on method '
                'and outcome.',
            skills: ['Scientific Writing', 'Research'],
          ),
        ];
      case DreamCategory.sports:
        return const [
          RecommendedProject(
            title: 'Personal training log',
            description:
                'Track a short training plan and reflect on your progress and '
                'discipline.',
            skills: ['Goal Setting', 'Discipline'],
          ),
          RecommendedProject(
            title: 'Coach a peer',
            description:
                'Teach a beginner a skill you know well to build leadership and '
                'communication.',
            skills: ['Teamwork', 'Communication'],
          ),
        ];
      default:
        return const [
          RecommendedProject(
            title: 'Share what you are learning',
            description:
                'Create a short post, talk or write-up explaining something '
                'you are learning about your dream.',
            skills: ['Communication', 'Self-Management'],
          ),
          RecommendedProject(
            title: 'Interview someone in the field',
            description:
                'Have a respectful conversation with someone connected to your '
                'dream and note what you learn.',
            skills: ['Networking', 'Research'],
          ),
        ];
    }
  }
}

/// A concrete recommended project with rationale.
class RecommendedProject {
  const RecommendedProject({
    required this.title,
    required this.description,
    required this.skills,
  });

  final String title;
  final String description;
  final List<String> skills;
}
