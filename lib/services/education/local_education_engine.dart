import '../../data/local_education_data.dart';
import '../../models/course.dart';
import '../../models/dream.dart';
import '../../models/enums.dart';
import '../../models/learning_module.dart';
import '../../models/learning_path.dart';
import '../../models/learning_resource.dart';
import '../../models/roadmap.dart';
import '../../models/user_profile.dart';
import 'education_engine.dart';

/// A template describing a single learning module before it becomes a concrete
/// [LearningModule].
typedef _Module = ({
  String title,
  String description,
  String skill,
  LearningLevel level,
  int? minutes,
  List<String> resourceIds,
});

/// A local, rule-based Education Engine.
///
/// It generates a structured, ordered [LearningPath] from the user's dream
/// category, then personalizes it slightly based on education level and current
/// stage. This is TEMPORARY and will later be replaced by a backend /
/// recommendation engine behind the unchanged [EducationEngine] interface.
class LocalEducationEngine implements EducationEngine {
  @override
  Future<LearningPath> generateLearningPath(
    Dream dream,
    Roadmap? roadmap,
    UserProfile? profile,
  ) async {
    final category = dream.category;
    final baseModules = _categoryModules(category);
    final modules = _personalize(baseModules, dream, profile);

    final now = DateTime.now();
    final path = LearningPath(
      id: 'path-${now.microsecondsSinceEpoch}',
      dreamId: dream.id,
      title: 'Learning for ${dream.title}',
      description: 'Build the knowledge and skills to move toward your dream.',
      createdAt: now,
      updatedAt: now,
    );

    path.modules = _buildModules(path.id, modules);
    return path;
  }

  // -------------------------------------------------------------------------
  // Module construction
  // -------------------------------------------------------------------------

  List<LearningModule> _buildModules(String pathId, List<_Module> templates) {
    final list = <LearningModule>[];
    for (var i = 0; i < templates.length; i++) {
      final t = templates[i];
      list.add(
        LearningModule(
          id: 'module-$pathId-$i',
          learningPathId: pathId,
          title: t.title,
          description: t.description,
          order: i,
          estimatedMinutes: t.minutes,
          isCompleted: false,
          resources: t.resourceIds
              .map((id) => LocalEducationData.sharedResources[id])
              .whereType<LearningResource>()
              .toList(),
          skill: t.skill,
          level: t.level,
        ),
      );
    }
    return list;
  }

  /// Adjusts the base modules for education level and current stage. Kept
  /// deterministic and gentle — it never removes content, only reorders and
  /// may prepend a foundational module for earlier-stage learners.
  List<_Module> _personalize(
    List<_Module> modules,
    Dream dream,
    UserProfile? profile,
  ) {
    final education = profile?.educationLevel;
    final stage = dream.currentStage;

    final earlyEducation = education == EducationLevel.secondarySchool ||
        education == EducationLevel.highSchool;
    final alreadyLearning =
        stage == CurrentStage.learning || stage == CurrentStage.buildingSkills;
    final advanced = education == EducationLevel.university ||
        education == EducationLevel.graduate ||
        education == EducationLevel.college;

    // Early-stage / younger learners benefit from a "how to learn" foundation.
    if (earlyEducation &&
        !modules.any((m) => m.title.toLowerCase().contains('how to learn'))) {
      modules = [
        (
          title: 'How to Learn Effectively',
          description:
              'Set up habits for focused study — this supports every later '
              'module. Learn to plan your time and check your own progress.',
          skill: 'Self-Management',
          level: LearningLevel.beginner,
          minutes: 60,
          resourceIds: const ['res-guide', 'res-practice'],
        ),
        ...modules,
      ];
    }

    // University / advanced learners who are already studying likely need the
    // hands-on / advanced content sooner. We gently move practical modules
    // earlier while preserving overall ordering.
    if ((advanced || alreadyLearning) && modules.length > 2) {
      modules = _biasPractical(modules);
    }

    return modules;
  }

  /// Reorders so "project / practice / apply" style modules come earlier for
  /// users who are already learning, without disrupting the logical path.
  List<_Module> _biasPractical(List<_Module> modules) {
    final here = modules.where((m) {
      final t = m.title.toLowerCase();
      return t.contains('project') ||
          t.contains('practice') ||
          t.contains('apply') ||
          t.contains('build');
    }).toList();
    if (here.isEmpty) return modules;
    final rest = modules.where((m) => !here.contains(m)).toList();
    return [...rest, ...here];
  }

  // -------------------------------------------------------------------------
  // Category templates
  // -------------------------------------------------------------------------

  List<_Module> _categoryModules(DreamCategory? category) {
    switch (category) {
      case DreamCategory.technology:
        return _technologyModules();
      case DreamCategory.engineering:
        return _engineeringModules();
      case DreamCategory.medicineHealth:
        return _medicineModules();
      case DreamCategory.business:
        return _businessModules();
      case DreamCategory.science:
        return _scienceModules();
      case DreamCategory.artsMedia:
        return _artsModules();
      case DreamCategory.sports:
        return _sportsModules();
      default:
        return _genericModules();
    }
  }

  List<_Module> _technologyModules() {
    return const [
      (
        title: 'Digital Foundations',
        description:
            'How computers and the internet work, and how to use digital '
            'tools confidently.',
        skill: 'Digital Literacy',
        level: LearningLevel.beginner,
        minutes: 120,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Programming Basics',
        description:
            'Variables, conditions, loops and functions in a '
            'beginner-friendly language.',
        skill: 'Programming',
        level: LearningLevel.beginner,
        minutes: 180,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Programming Practice',
        description:
            'Apply programming basics by solving small, real problems.',
        skill: 'Programming',
        level: LearningLevel.beginner,
        minutes: 240,
        resourceIds: ['res-practice', 'res-project'],
      ),
      (
        title: 'Data Structures',
        description:
            'Understand arrays, lists, stacks, queues and basic algorithm '
            'thinking.',
        skill: 'Problem Solving',
        level: LearningLevel.intermediate,
        minutes: 300,
        resourceIds: ['res-guide', 'res-book'],
      ),
      (
        title: 'Databases',
        description:
            'Store, query and manage data with SQL and simple schemas.',
        skill: 'Databases',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Git & GitHub',
        description:
            'Version control basics and collaborating on code with others.',
        skill: 'Version Control',
        level: LearningLevel.beginner,
        minutes: 120,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Build Projects',
        description:
            'Finish small projects that turn your skills into real evidence.',
        skill: 'Project Work',
        level: LearningLevel.intermediate,
        minutes: 360,
        resourceIds: ['res-project'],
      ),
      (
        title: 'Computer Science Fundamentals',
        description:
            'Core CS ideas that deepen your understanding of how software '
            'works.',
        skill: 'Critical Thinking',
        level: LearningLevel.intermediate,
        minutes: 300,
        resourceIds: ['res-book', 'res-guide'],
      ),
      (
        title: 'Portfolio & Sharing',
        description:
            'Present your projects and your learning in a simple portfolio.',
        skill: 'Portfolio Presentation',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide', 'res-project'],
      ),
    ];
  }

  List<_Module> _engineeringModules() {
    return const [
      (
        title: 'Mathematics Foundations',
        description:
            'Algebra, geometry and pre-calculus that support every '
            'engineering branch.',
        skill: 'Mathematics',
        level: LearningLevel.beginner,
        minutes: 300,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Physics Fundamentals',
        description:
            'Forces, energy and mechanics — the physical basis of '
            'engineering.',
        skill: 'Physics',
        level: LearningLevel.beginner,
        minutes: 300,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Engineering Fundamentals',
        description:
            'How engineers approach problems, design and build responsibly.',
        skill: 'Problem Solving',
        level: LearningLevel.beginner,
        minutes: 240,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Technical Drawing & CAD',
        description:
            'Read and produce technical drawings and basic CAD models.',
        skill: 'Technical Drawing',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Practical Projects',
        description:
            'Design and build small hands-on projects that apply engineering '
            'thinking.',
        skill: 'Project Work',
        level: LearningLevel.intermediate,
        minutes: 360,
        resourceIds: ['res-project'],
      ),
      (
        title: 'Engineering Research',
        description:
            'Learn to explore and verify engineering ideas using reliable '
            'sources.',
        skill: 'Research',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide', 'res-book'],
      ),
    ];
  }

  List<_Module> _medicineModules() {
    return const [
      (
        title: 'Foundations of Biology',
        description:
            'Cells, genetics and body systems — a base for health studies.',
        skill: 'Biology',
        level: LearningLevel.beginner,
        minutes: 300,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Introductory Chemistry',
        description:
            'Atoms, molecules and reactions relevant to health science.',
        skill: 'Chemistry',
        level: LearningLevel.beginner,
        minutes: 300,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Mathematics for Health',
        description:
            'Maths used in health sciences — measurements, dosages and '
            'statistics basics.',
        skill: 'Mathematics',
        level: LearningLevel.beginner,
        minutes: 180,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Health Sciences',
        description:
            'Overview of the human body, public health and healthcare roles.',
        skill: 'Health Knowledge',
        level: LearningLevel.intermediate,
        minutes: 300,
        resourceIds: ['res-guide', 'res-book'],
      ),
      (
        title: 'Study Techniques',
        description:
            'Effective, consistent ways to study and revise health content.',
        skill: 'Study Habits',
        level: LearningLevel.beginner,
        minutes: 120,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Scientific Communication',
        description:
            'Explain scientific ideas clearly and honestly, in writing and '
            'in person.',
        skill: 'Communication',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Research Fundamentals & University Prep',
        description:
            'How to research prerequisites and prepare strong applications '
            'for health programs.',
        skill: 'Research',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-guide', 'res-project'],
      ),
    ];
  }

  List<_Module> _businessModules() {
    return const [
      (
        title: 'Business Fundamentals',
        description:
            'Planning, pricing, customers and how businesses make money.',
        skill: 'Business Fundamentals',
        level: LearningLevel.beginner,
        minutes: 240,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Finance Basics',
        description:
            'Budgeting, saving, pricing and simple bookkeeping.',
        skill: 'Finance',
        level: LearningLevel.beginner,
        minutes: 240,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Marketing & Communication',
        description:
            'Reach and communicate with potential customers clearly.',
        skill: 'Marketing',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Customer Research',
        description:
            'Understand who your customers are and what they need.',
        skill: 'Market Research',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Product Development',
        description:
            'Turn an idea into a simple, low-cost product or experiment.',
        skill: 'Problem Solving',
        level: LearningLevel.intermediate,
        minutes: 300,
        resourceIds: ['res-project'],
      ),
      (
        title: 'Entrepreneurship',
        description:
            'Foundations of starting and growing a responsible venture.',
        skill: 'Entrepreneurship',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-book'],
      ),
      (
        title: 'Leadership & Teamwork',
        description:
            'Work well with others and lead small teams or projects.',
        skill: 'Leadership',
        level: LearningLevel.advanced,
        minutes: 180,
        resourceIds: ['res-guide', 'res-book'],
      ),
    ];
  }

  List<_Module> _scienceModules() {
    return const [
      (
        title: 'Mathematics for Science',
        description:
            'Maths that supports data analysis and scientific reasoning.',
        skill: 'Mathematics',
        level: LearningLevel.beginner,
        minutes: 300,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'The Scientific Method',
        description:
            'Ask questions, form hypotheses and plan simple experiments.',
        skill: 'Research',
        level: LearningLevel.beginner,
        minutes: 180,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Research Skills',
        description:
            'Gather and evaluate reliable sources and evidence.',
        skill: 'Research',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Data Analysis',
        description:
            'Collect, organise and interpret data accurately.',
        skill: 'Data Analysis',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Scientific Writing',
        description:
            'Write and present scientific results clearly and honestly.',
        skill: 'Scientific Writing',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Laboratory Fundamentals',
        description:
            'Safety and basic practical skills for working in a lab setting.',
        skill: 'Lab Skills',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Specialized Subject Knowledge',
        description:
            'Deepen knowledge in your chosen branch of science.',
        skill: 'Critical Thinking',
        level: LearningLevel.advanced,
        minutes: 360,
        resourceIds: ['res-book', 'res-practice'],
      ),
    ];
  }

  List<_Module> _artsModules() {
    return const [
      (
        title: 'Creative Fundamentals',
        description:
            'Core principles and practice habits of your chosen craft.',
        skill: 'Creative Skills',
        level: LearningLevel.beginner,
        minutes: 240,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Technical Skills',
        description:
            'The tools and techniques specific to your creative direction.',
        skill: 'Creative Skills',
        level: LearningLevel.intermediate,
        minutes: 300,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Portfolio Development',
        description:
            'Collect and refine your best work into a clear portfolio.',
        skill: 'Portfolio Presentation',
        level: LearningLevel.intermediate,
        minutes: 300,
        resourceIds: ['res-project'],
      ),
      (
        title: 'Storytelling',
        description:
            'Build compelling narratives and emotional connection in your work.',
        skill: 'Storytelling',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide', 'res-book'],
      ),
      (
        title: 'Digital Tools',
        description:
            'Use digital tools to create, edit and share your work.',
        skill: 'Digital Literacy',
        level: LearningLevel.beginner,
        minutes: 180,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Publishing & Sharing',
        description:
            'Share your work online or at small events to reach an audience.',
        skill: 'Communication',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Professional Practice',
        description:
            'Present yourself, work with clients and manage your creative '
            'career.',
        skill: 'Professional Skills',
        level: LearningLevel.advanced,
        minutes: 180,
        resourceIds: ['res-guide', 'res-book'],
      ),
    ];
  }

  List<_Module> _sportsModules() {
    return const [
      (
        title: 'Sport Fundamentals',
        description:
            'Rules, basic skills and safe technique of your sport.',
        skill: 'Sport Fundamentals',
        level: LearningLevel.beginner,
        minutes: 240,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Physical Training Knowledge',
        description:
            'Understand conditioning, recovery and balanced training.',
        skill: 'Physical Conditioning',
        level: LearningLevel.intermediate,
        minutes: 240,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Tactical Knowledge',
        description:
            'Learn the strategies and decision-making of your sport.',
        skill: 'Tactics',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Performance Analysis',
        description:
            'Track and review your performance to guide improvement.',
        skill: 'Self-Management',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-practice'],
      ),
      (
        title: 'Competition Preparation',
        description:
            'Prepare mentally and physically for competitions and tests.',
        skill: 'Resilience',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Sports Communication',
        description:
            'Communicate well with coaches, teammates and the community.',
        skill: 'Communication',
        level: LearningLevel.beginner,
        minutes: 120,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Career Planning',
        description:
            'Plan education and career options alongside your sporting goals.',
        skill: 'Planning',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide', 'res-book'],
      ),
    ];
  }

  List<_Module> _genericModules() {
    return const [
      (
        title: 'Foundations of Your Field',
        description:
            'Build a broad understanding of what your chosen field involves.',
        skill: 'Field Knowledge',
        level: LearningLevel.beginner,
        minutes: 240,
        resourceIds: ['res-guide', 'res-video'],
      ),
      (
        title: 'Core Knowledge',
        description:
            'Learn the key concepts and information your goal requires.',
        skill: 'Core Knowledge',
        level: LearningLevel.beginner,
        minutes: 300,
        resourceIds: ['res-guide', 'res-book'],
      ),
      (
        title: 'Practical Skills',
        description:
            'Develop the hands-on skills that move you closer to your goal.',
        skill: 'Practical Skills',
        level: LearningLevel.intermediate,
        minutes: 300,
        resourceIds: ['res-guide', 'res-practice'],
      ),
      (
        title: 'Projects',
        description:
            'Complete small projects to apply and demonstrate your learning.',
        skill: 'Project Work',
        level: LearningLevel.intermediate,
        minutes: 360,
        resourceIds: ['res-project'],
      ),
      (
        title: 'Portfolio & Evidence',
        description:
            'Collect evidence of what you have learned and built.',
        skill: 'Portfolio Presentation',
        level: LearningLevel.intermediate,
        minutes: 180,
        resourceIds: ['res-guide'],
      ),
      (
        title: 'Advanced Learning',
        description:
            'Go deeper in the areas most important for reaching your goal.',
        skill: 'Critical Thinking',
        level: LearningLevel.advanced,
        minutes: 300,
        resourceIds: ['res-book', 'res-practice'],
      ),
    ];
  }

  /// Courses available for a dream category (used by the course repository and
  /// recommendations). Exposed here so the engine becomes the single source of
  /// education content for the local engine, replaceable later as one unit.
  List<Course> coursesFor(DreamCategory? category) {
    return LocalEducationData.coursesFor(category);
  }
}
