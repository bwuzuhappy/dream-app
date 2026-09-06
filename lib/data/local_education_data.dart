import '../models/course.dart';
import '../models/enums.dart';
import '../models/learning_resource.dart';

/// Development-only education dataset.
///
/// This is safely separated from production data. It contains a small, realistic
/// set of sample courses. Every course carries a `isFree` flag and most do NOT
/// include external `url`s — the UI shows a placeholder instead of an invalid
/// link. Later this is replaced by a backend / course provider.
class LocalEducationData {
  LocalEducationData._();

  /// Courses available per dream category (deterministic for the local engine).
  static Map<DreamCategory, List<Course>> get coursesByCategory {
    return {
      DreamCategory.technology: _technologyCourses,
      DreamCategory.engineering: _engineeringCourses,
      DreamCategory.medicineHealth: _medicineCourses,
      DreamCategory.business: _businessCourses,
      DreamCategory.science: _scienceCourses,
      DreamCategory.artsMedia: _artsCourses,
      DreamCategory.sports: _sportsCourses,
      DreamCategory.other: _genericCourses,
    };
  }

  /// Courses for a dream category, falling back to a generic set.
  static List<Course> coursesFor(DreamCategory? category) {
    if (category == null) return _genericCourses;
    return coursesByCategory[category] ?? _genericCourses;
  }

  // -------------------------------------------------------------------------
  // Technology
  // -------------------------------------------------------------------------

  static final List<Course> _technologyCourses = [
    const Course(
      id: 'tech-1',
      title: 'Programming Fundamentals',
      provider: 'Sample Course Provider',
      description:
          'Learn variables, conditions, loops and functions in a '
          'beginner-friendly language.',
      category: 'Technology',
      skill: 'Programming',
      level: LearningLevel.beginner,
      duration: '~3 hours',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'tech-2',
      title: 'Python for Beginners',
      provider: 'Sample Course Provider',
      description:
          'A gentle introduction to Python, a versatile first programming '
          'language.',
      category: 'Technology',
      skill: 'Programming',
      level: LearningLevel.beginner,
      duration: '~5 hours',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'tech-3',
      title: 'Data Structures & Algorithms',
      provider: 'Sample University',
      description:
          'Understand arrays, lists, stacks, queues and basic algorithm '
          'thinking.',
      category: 'Technology',
      skill: 'Problem Solving',
      level: LearningLevel.intermediate,
      duration: 'several weeks',
      format: CourseFormat.online,
      isFree: false,
    ),
    const Course(
      id: 'tech-4',
      title: 'Git & Collaboration',
      provider: 'Sample Course Provider',
      description:
          'Learn version control with Git and how teams collaborate on code.',
      category: 'Technology',
      skill: 'Version Control',
      level: LearningLevel.beginner,
      duration: '~2 hours',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'tech-5',
      title: 'Databases for Developers',
      provider: 'Sample Course Provider',
      description:
          'Basics of storing, querying and managing data with SQL.',
      category: 'Technology',
      skill: 'Databases',
      level: LearningLevel.intermediate,
      duration: 'a few weeks',
      format: CourseFormat.hybrid,
      isFree: false,
    ),
  ];

  // -------------------------------------------------------------------------
  // Engineering
  // -------------------------------------------------------------------------

  static final List<Course> _engineeringCourses = [
    const Course(
      id: 'eng-1',
      title: 'Mathematics Foundations',
      provider: 'Sample Course Provider',
      description:
          'Algebra, geometry and pre-calculus essentials that support '
          'engineering study.',
      category: 'Engineering',
      skill: 'Mathematics',
      level: LearningLevel.beginner,
      duration: 'several weeks',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'eng-2',
      title: 'Introduction to Physics',
      provider: 'Sample University',
      description:
          'Core physics concepts — mechanics, forces and energy — for '
          'engineering.',
      category: 'Engineering',
      skill: 'Physics',
      level: LearningLevel.intermediate,
      duration: 'a semester',
      format: CourseFormat.online,
      isFree: false,
    ),
    const Course(
      id: 'eng-3',
      title: 'Technical Drawing & CAD',
      provider: 'Sample Course Provider',
      description:
          'Learn to read and produce technical drawings and basic CAD models.',
      category: 'Engineering',
      skill: 'Technical Drawing',
      level: LearningLevel.beginner,
      duration: 'a few weeks',
      format: CourseFormat.hybrid,
      isFree: true,
    ),
  ];

  // -------------------------------------------------------------------------
  // Medicine & Health
  // -------------------------------------------------------------------------

  static final List<Course> _medicineCourses = [
    const Course(
      id: 'med-1',
      title: 'Foundations of Biology',
      provider: 'Sample Course Provider',
      description:
          'Cells, genetics and body systems — a solid base for health studies.',
      category: 'Medicine & Health',
      skill: 'Biology',
      level: LearningLevel.beginner,
      duration: 'several weeks',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'med-2',
      title: 'Introductory Chemistry',
      provider: 'Sample Course Provider',
      description:
          'Atoms, molecules and reactions relevant to health science.',
      category: 'Medicine & Health',
      skill: 'Chemistry',
      level: LearningLevel.beginner,
      duration: 'several weeks',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'med-3',
      title: 'Study Techniques for Exams',
      provider: 'Sample Course Provider',
      description:
          'Effective, evidence-informed ways to study and revise consistently.',
      category: 'Medicine & Health',
      skill: 'Study Habits',
      level: LearningLevel.beginner,
      duration: '~2 hours',
      format: CourseFormat.online,
      isFree: true,
    ),
  ];

  // -------------------------------------------------------------------------
  // Business
  // -------------------------------------------------------------------------

  static final List<Course> _businessCourses = [
    const Course(
      id: 'bus-1',
      title: 'Business Fundamentals',
      provider: 'Sample Course Provider',
      description:
          'Planning, pricing, customers and how businesses make money.',
      category: 'Business',
      skill: 'Business Fundamentals',
      level: LearningLevel.beginner,
      duration: 'a few weeks',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'bus-2',
      title: 'Finance Basics',
      provider: 'Sample Course Provider',
      description:
          'Budgeting, saving, pricing and simple bookkeeping for small ventures.',
      category: 'Business',
      skill: 'Finance',
      level: LearningLevel.intermediate,
      duration: 'a few weeks',
      format: CourseFormat.online,
      isFree: false,
    ),
    const Course(
      id: 'bus-3',
      title: 'Marketing & Communication',
      provider: 'Sample Course Provider',
      description:
          'Reach and communicate with potential customers clearly and simply.',
      category: 'Business',
      skill: 'Marketing',
      level: LearningLevel.intermediate,
      duration: 'a few weeks',
      format: CourseFormat.online,
      isFree: true,
    ),
  ];

  // -------------------------------------------------------------------------
  // Science
  // -------------------------------------------------------------------------

  static final List<Course> _scienceCourses = [
    const Course(
      id: 'sci-1',
      title: 'Scientific Method & Research Skills',
      provider: 'Sample Course Provider',
      description:
          'Ask questions, design simple experiments and think critically.',
      category: 'Science',
      skill: 'Research',
      level: LearningLevel.beginner,
      duration: 'a few weeks',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'sci-2',
      title: 'Data Analysis Essentials',
      provider: 'Sample University',
      description:
          'Collect, organise and interpret data — a core science skill.',
      category: 'Science',
      skill: 'Data Analysis',
      level: LearningLevel.intermediate,
      duration: 'several weeks',
      format: CourseFormat.online,
      isFree: false,
    ),
    const Course(
      id: 'sci-3',
      title: 'Scientific Writing',
      provider: 'Sample University',
      description:
          'Write and explain scientific results clearly and honestly.',
      category: 'Science',
      skill: 'Scientific Writing',
      level: LearningLevel.intermediate,
      duration: 'a few weeks',
      format: CourseFormat.hybrid,
      isFree: true,
    ),
  ];

  // -------------------------------------------------------------------------
  // Arts & Media
  // -------------------------------------------------------------------------

  static final List<Course> _artsCourses = [
    const Course(
      id: 'art-1',
      title: 'Creative Fundamentals',
      provider: 'Sample Course Provider',
      description:
          'Core principles and practice habits of your chosen creative craft.',
      category: 'Arts & Media',
      skill: 'Creative Skills',
      level: LearningLevel.beginner,
      duration: 'several weeks',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'art-2',
      title: 'Storytelling for Creators',
      provider: 'Sample Course Provider',
      description:
          'Build compelling stories and emotional connection in your work.',
      category: 'Arts & Media',
      skill: 'Storytelling',
      level: LearningLevel.intermediate,
      duration: 'a few weeks',
      format: CourseFormat.online,
      isFree: true,
    ),
    const Course(
      id: 'art-3',
      title: 'Build Your Portfolio',
      provider: 'Sample Course Provider',
      description:
          'Select, present and publish your best creative work.',
      category: 'Arts & Media',
      skill: 'Portfolio Presentation',
      level: LearningLevel.intermediate,
      duration: 'a few weeks',
      format: CourseFormat.selfPaced,
      isFree: false,
    ),
  ];

  // -------------------------------------------------------------------------
  // Sports
  // -------------------------------------------------------------------------

  static final List<Course> _sportsCourses = [
    const Course(
      id: 'spo-1',
      title: 'Sport Fundamentals & Technique',
      provider: 'Sample Course Provider',
      description:
          'Master the basic skills, rules and safe technique of your sport.',
      category: 'Sports',
      skill: 'Sport Fundamentals',
      level: LearningLevel.beginner,
      duration: 'Ongoing',
      format: CourseFormat.inPerson,
      isFree: true,
    ),
    const Course(
      id: 'spo-2',
      title: 'Training & Conditioning Principles',
      provider: 'Sample Course Provider',
      description:
          'Build consistent, balanced fitness and recovery habits.',
      category: 'Sports',
      skill: 'Physical Conditioning',
      level: LearningLevel.intermediate,
      duration: 'Ongoing',
      format: CourseFormat.inPerson,
      isFree: false,
    ),
    const Course(
      id: 'spo-3',
      title: 'Sports Nutrition & Recovery',
      provider: 'Sample Course Provider',
      description:
          'Understand energy, food and rest to support performance.',
      category: 'Sports',
      skill: 'Physical Conditioning',
      level: LearningLevel.beginner,
      duration: 'a few hours',
      format: CourseFormat.online,
      isFree: true,
    ),
  ];

  // -------------------------------------------------------------------------
  // Generic / Other
  // -------------------------------------------------------------------------

  static final List<Course> _genericCourses = [
    const Course(
      id: 'gen-1',
      title: 'Foundations of Your Field',
      provider: 'Sample Course Provider',
      description:
          'Build a broad understanding of what your chosen field involves.',
      category: 'Other',
      skill: 'Field Knowledge',
      level: LearningLevel.beginner,
      duration: 'a few weeks',
      format: CourseFormat.selfPaced,
      isFree: true,
    ),
    const Course(
      id: 'gen-2',
      title: 'Practical Skills for Your Goal',
      provider: 'Sample Course Provider',
      description:
          'Hands-on skills that move you closer to your specific goal.',
      category: 'Other',
      skill: 'Practical Skills',
      level: LearningLevel.intermediate,
      duration: 'a few weeks',
      format: CourseFormat.online,
      isFree: true,
    ),
    const Course(
      id: 'gen-3',
      title: 'Personal Project & Portfolio',
      provider: 'Sample Course Provider',
      description:
          'Turn your skills into evidence through a small project.',
      category: 'Other',
      skill: 'Project Work',
      level: LearningLevel.intermediate,
      duration: 'Ongoing',
      format: CourseFormat.selfPaced,
      isFree: false,
    ),
  ];

  /// A small pool of generic resource templates used to give modules content
  /// without inventing external links. Shared across categories where relevant.
  static const Map<String, LearningResource> sharedResources = {
    'res-guide': LearningResource(
      id: 'res-guide',
      title: 'Beginner study guide',
      type: LearningResourceType.article,
      provider: 'Sample Library',
      description: 'A plain-language guide to get started with this topic.',
      level: LearningLevel.beginner,
      isFree: true,
    ),
    'res-practice': LearningResource(
      id: 'res-practice',
      title: 'Practice exercises',
      type: LearningResourceType.practice,
      provider: 'Sample Practice',
      description: 'Small exercises to apply what you have learned.',
      level: LearningLevel.beginner,
      isFree: true,
    ),
    'res-video': LearningResource(
      id: 'res-video',
      title: 'Introductory video',
      type: LearningResourceType.video,
      provider: 'Sample Media',
      description: 'A short video overview of the core ideas.',
      level: LearningLevel.beginner,
      isFree: true,
    ),
    'res-book': LearningResource(
      id: 'res-book',
      title: 'Recommended reading',
      type: LearningResourceType.book,
      provider: 'Sample Library',
      description: 'A well-regarded book for deeper understanding.',
      level: LearningLevel.intermediate,
      isFree: false,
    ),
    'res-project': LearningResource(
      id: 'res-project',
      title: 'Mini project',
      type: LearningResourceType.project,
      provider: 'Sample Practice',
      description: 'A small project to make your learning concrete.',
      level: LearningLevel.intermediate,
      isFree: true,
    ),
  };
}
