import '../../models/dream.dart';
import '../../models/education_path.dart';
import '../../models/enums.dart';
import '../../models/roadmap.dart';
import '../../models/roadmap_step.dart';
import '../../models/skill.dart';
import '../../models/user_profile.dart';
import 'dream_engine.dart';

/// A template describing a single roadmap step before it becomes a concrete
/// [RoadmapStep].
typedef _Step = ({
  String title,
  String description,
  RoadmapStepCategory category,
  List<String> skills,
  List<String> resources,
  String? effort,
});

/// A local, rule-based Dream Engine.
///
/// This generates structured, ordered, achievable pathways using sensible
/// starter templates per dream category, then personalizes them based on the
/// user's current stage, education level and challenges.
///
/// This is TEMPORARY: it will later be replaced by a backend/AI-powered engine
/// behind the unchanged [DreamEngine] interface. It intentionally avoids vague
/// advice ("work hard", "believe in yourself") in favour of concrete, actionable
/// steps.
class LocalDreamEngine implements DreamEngine {
  @override
  Future<DreamPlan> generateRoadmap(
    Dream dream,
    UserProfile? profile,
  ) async {
    final category = dream.category;
    final baseSteps = _categorySteps(category);
    final baseSkills = _categorySkills(category);
    final baseEducation = _categoryEducation(dream);

    // Personalize ordering / emphasis based on stage and challenges.
    final orderedSteps = _personalize(baseSteps, dream, profile);
    final skills = _mergeSkills(baseSkills, orderedSteps);

    final roadmap = _buildRoadmap(dream, orderedSteps);
    return DreamPlan(
      roadmap: roadmap,
      skills: skills,
      educationPaths: baseEducation,
    );
  }

  // ---------------------------------------------------------------------------
  // Roadmap construction
  // ---------------------------------------------------------------------------

  Roadmap _buildRoadmap(Dream dream, List<_Step> steps) {
    final now = DateTime.now();
    final roadmap = Roadmap(
      id: 'roadmap-${now.microsecondsSinceEpoch}',
      dreamId: dream.id,
      title: 'Your Dream Path',
      description: 'A path to ${dream.title}.',
      createdAt: now,
      updatedAt: now,
    );

    final list = <RoadmapStep>[];
    for (var i = 0; i < steps.length; i++) {
      final s = steps[i];
      // The very first step is marked current so the user knows where to start.
      final isCurrent = i == 0;
      list.add(
        RoadmapStep(
          id: 'step-${roadmap.id}-$i',
          roadmapId: roadmap.id,
          title: s.title,
          description: s.description,
          category: s.category,
          order: i,
          isCompleted: false,
          isCurrent: isCurrent,
          estimatedEffort: s.effort,
          skills: s.skills,
          resources: s.resources,
          createdAt: now,
        ),
      );
    }
    roadmap.steps = list;
    return roadmap;
  }

  // ---------------------------------------------------------------------------
  // Personalization
  // ---------------------------------------------------------------------------

  /// Re-orders and emphasizes the base steps so the roadmap matches where the
  /// user is and the challenges they raised.
  List<_Step> _personalize(
    List<_Step> steps,
    Dream dream,
    UserProfile? profile,
  ) {
  var ordered = List<_Step>.from(steps);
  final challenges = dream.challenges;
  final education = profile?.educationLevel;

    // If the user is already pursuing or building, permit slightly reordered
    // emphasis but keep the ordered journey intact. The base templates are
    // already ordered for progression, so we only tweak when strongly relevant.

    // Exploration / early stages: keep exploration and understanding steps at
    // the front. Base templates already lead with understanding; nothing extra
    // needed here beyond ensuring the first step is gentle when the user is
    // early.

    // Education-sensitive adjustments.
    if (education == EducationLevel.university ||
        education == EducationLevel.graduate) {
      // University-level users may already have some foundations; surface
      // career/experience steps earlier by de-duplicating foundation-education
      // steps. We keep it simple: nothing is removed, but foundation education
      // steps are tuned in the template.

      // A user in university likely needs experience & applications more than
      // another intro course — move 'portfolio/experience' style steps up.
      ordered = _biasOrder(ordered, {
        RoadmapStepCategory.experience,
        RoadmapStepCategory.portfolio,
        RoadmapStepCategory.application,
        RoadmapStepCategory.opportunity,
      });
    }

    // Challenge-driven emphasis.
    if (challenges.contains(DreamChallenge.dontKnowWhereToStart)) {
      // Make the first step extremely simple and explanatory.
      ordered = _ensureGentleStart(ordered, dream);
    }
    if (challenges.contains(DreamChallenge.needSkills)) {
      ordered = _biasOrder(
        ordered,
        {RoadmapStepCategory.skill, RoadmapStepCategory.education},
      );
    }
    if (challenges.contains(DreamChallenge.needEducation)) {
      ordered = _biasOrder(ordered, {RoadmapStepCategory.education});
    }
    if (challenges.contains(DreamChallenge.needExperience)) {
      ordered = _biasOrder(
        ordered,
        {RoadmapStepCategory.experience, RoadmapStepCategory.portfolio},
      );
    }
    if (challenges.contains(DreamChallenge.needMentorship) ||
        challenges.contains(DreamChallenge.noConnections)) {
      ordered = _biasOrder(
        ordered,
        {RoadmapStepCategory.networking, RoadmapStepCategory.opportunity},
      );
    }
    if (challenges.contains(DreamChallenge.dontKnowOpportunities)) {
      ordered = _biasOrder(
        ordered,
        {RoadmapStepCategory.opportunity, RoadmapStepCategory.application},
      );
    }
    if (challenges.contains(DreamChallenge.needMoney)) {
      ordered = _biasOrder(
        ordered,
        {
          RoadmapStepCategory.opportunity,
          RoadmapStepCategory.application,
          RoadmapStepCategory.education,
        },
      );
    }

    return ordered;
  }

  /// Re-sorts so that steps whose category is in [preferred] come earlier,
  /// while preserving the relative order within each group. This nudges a
  /// pathway without destroying its logical ordering.
  List<_Step> _biasOrder(
    List<_Step> steps,
    Set<RoadmapStepCategory> preferred,
  ) {
    final front = <_Step>[];
    final back = <_Step>[];
    for (final s in steps) {
      if (preferred.contains(s.category)) {
        front.add(s);
      } else {
        back.add(s);
      }
    }
    return [...front, ...back];
  }

  /// Ensures the first step is a gentle, explanatory action when the user says
  /// they don't know where to start. If the first step already reads as an
  /// approachable "understand / explore" step, it is left as is.
  List<_Step> _ensureGentleStart(List<_Step> steps, Dream dream) {
    if (steps.isEmpty) return steps;
    final first = steps.first;
    final firstIsGentle =
        first.category == RoadmapStepCategory.foundation ||
        first.title.toLowerCase().contains('understand') ||
        first.title.toLowerCase().contains('explore') ||
        first.title.toLowerCase().contains('define') ||
        first.title.toLowerCase().contains('clarify');
    if (firstIsGentle) return steps;

    // Prepend an approachable "start here" exploration step.
    final userName = dream.title;
    return [
      (
        title: 'Start by exploring what you want',
        description:
            'You don\'t need to figure everything out today. Take one small '
            'step: look up what "$userName" involves and write down what '
            'interests you most. There is no wrong answer at this stage.',
        category: RoadmapStepCategory.foundation,
        skills: const ['Research', 'Self-reflection'],
        resources: const ['Career articles', 'People in the field'],
        effort: '1–2 hours',
      ),
      ...steps,
    ];
  }

  // ---------------------------------------------------------------------------
  // Skills / education assembly
  // ---------------------------------------------------------------------------

  List<Skill> _mergeSkills(List<Skill> base, List<_Step> steps) {
    final byName = <String, Skill>{};
    for (final s in base) {
      byName[s.name] = s;
    }
    // Add skills that appear in the personalized steps but not the base list.
    for (final step in steps) {
      for (final name in step.skills) {
        if (!byName.containsKey(name)) {
          byName[name] = Skill(name: name, category: SkillCategory.professional);
        }
      }
    }
    return byName.values.toList();
  }

  // ---------------------------------------------------------------------------
  // Category templates
  // ---------------------------------------------------------------------------

  List<_Step> _categorySteps(DreamCategory? category) {
    switch (category) {
      case DreamCategory.technology:
        return _technologySteps();
      case DreamCategory.medicineHealth:
        return _medicineHealthSteps();
      case DreamCategory.engineering:
        return _engineeringSteps();
      case DreamCategory.business:
        return _businessSteps();
      case DreamCategory.artsMedia:
        return _artsMediaSteps();
      case DreamCategory.sports:
        return _sportsSteps();
      case DreamCategory.science:
        return _scienceSteps();
      default:
        return _otherSteps();
    }
  }

  List<Skill> _categorySkills(DreamCategory? category) {
    switch (category) {
      case DreamCategory.technology:
        return [
          Skill(name: 'Programming', category: SkillCategory.technical, importance: 5),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 5),
          Skill(name: 'Version Control', category: SkillCategory.digital, importance: 4),
          Skill(name: 'Maths & Logic', category: SkillCategory.academic, importance: 4),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Teamwork', category: SkillCategory.leadership, importance: 3),
        ];
      case DreamCategory.medicineHealth:
        return [
          Skill(name: 'Biology', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Chemistry', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Research', category: SkillCategory.academic, importance: 4),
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
          Skill(name: 'Research', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Scientific Writing', category: SkillCategory.academic, importance: 4),
          Skill(name: 'Critical Thinking', category: SkillCategory.academic, importance: 5),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Data Analysis', category: SkillCategory.digital, importance: 4),
        ];
      default:
        return [
          Skill(name: 'Research', category: SkillCategory.academic, importance: 4),
          Skill(name: 'Self-Management', category: SkillCategory.professional, importance: 4),
          Skill(name: 'Communication', category: SkillCategory.communication, importance: 4),
          Skill(name: 'Problem Solving', category: SkillCategory.technical, importance: 4),
          Skill(name: 'Networking', category: SkillCategory.professional, importance: 3),
        ];
    }
  }

  List<EducationPath> _categoryEducation(Dream dream) {
    final category = dream.category;
    // These are common pathway suggestions; none are claimed to be mandatory.
    switch (category) {
      case DreamCategory.technology:
        return [
          EducationPath(
            title: 'Computer Science',
            description: 'A common degree for software and tech careers.',
            level: "Bachelor's Degree",
            field: 'Computer Science',
          ),
          EducationPath(
            title: 'Coding Bootcamps & Courses',
            description: 'Short, focused programs to build practical skills.',
            level: 'Certificate',
            field: 'Programming',
          ),
        ];
      case DreamCategory.medicineHealth:
        return [
          EducationPath(
            title: 'Pre-Med / Health Sciences',
            description: 'Foundation for understanding human biology and health.',
            level: "Bachelor's Degree",
            field: 'Health Sciences',
          ),
          EducationPath(
            title: 'Medical School',
            description: 'Advanced training to become a doctor after prerequisites.',
            level: 'Professional Degree',
            field: 'Medicine',
          ),
        ];
      case DreamCategory.engineering:
        return [
          EducationPath(
            title: 'Engineering',
            description: 'A common degree pathway across engineering fields.',
            level: "Bachelor's Degree",
            field: 'Engineering',
          ),
          EducationPath(
            title: 'Technical & Vocational Training',
            description: 'Hands-on routes into specific engineering trades.',
            level: 'Vocational',
            field: 'Engineering',
          ),
        ];
      case DreamCategory.business:
        return [
          EducationPath(
            title: 'Business Administration',
            description: 'A broad foundation for business and entrepreneurship.',
            level: "Bachelor's Degree",
            field: 'Business',
          ),
          EducationPath(
            title: 'Entrepreneurship Programs',
            description: 'Programs and workshops focused on starting ventures.',
            level: 'Certificate',
            field: 'Business',
          ),
        ];
      case DreamCategory.artsMedia:
        return [
          EducationPath(
            title: 'Arts & Media',
            description: 'Degrees and diplomas across creative disciplines.',
            level: "Bachelor's Degree",
            field: 'Arts & Media',
          ),
          EducationPath(
            title: 'Short Courses & Workshops',
            description: 'Focused training to build specific creative skills.',
            level: 'Certificate',
            field: 'Creative',
          ),
        ];
      case DreamCategory.sports:
        return [
          EducationPath(
            title: 'Sports Science & Coaching',
            description: 'Pathways to understand training and coaching.',
            level: "Bachelor's Degree",
            field: 'Sports Science',
          ),
          EducationPath(
            title: 'Athletic Development Programs',
            description: 'Structured training and development opportunities.',
            level: 'Program',
            field: 'Sports',
          ),
        ];
      case DreamCategory.science:
        return [
          EducationPath(
            title: 'Science Degrees',
            description: 'Degrees across mathematics, physics, biology and more.',
            level: "Bachelor's Degree",
            field: 'Science',
          ),
          EducationPath(
            title: 'Research & Internships',
            description: 'Hands-on research experience to support a science path.',
            level: 'Program',
            field: 'Research',
          ),
        ];
      default:
        return [
          EducationPath(
            title: 'Explore relevant education',
            description: 'Look into courses, certificates or degrees matching your goal.',
            level: 'Varies',
            field: 'General',
          ),
        ];
    }
  }

  List<_Step> _technologySteps() {
    return const [
      (
        title: 'Understand your target role',
        description:
            'Research what the role you want (e.g. software engineer) actually '
            'involves on a day-to-day basis, the tools used and the skills most '
            'in demand.',
        category: RoadmapStepCategory.foundation,
        skills: ['Research'],
        resources: ['Career articles', 'Job descriptions'],
        effort: '2–3 hours',
      ),
      (
        title: 'Build digital foundations',
        description:
            'Learn how computers and the internet work at a basic level. '
            'Understand files, folders, browsers and how software is installed '
            'and runs.',
        category: RoadmapStepCategory.skill,
        skills: ['Digital Literacy', 'Computer Basics'],
        resources: ['Intro CS videos'],
        effort: '2–4 hours',
      ),
      (
        title: 'Learn programming',
        description:
            'Start with one beginner-friendly language and complete an '
            'introductory course. Focus on fundamentals: variables, loops, '
            'conditions and functions.',
        category: RoadmapStepCategory.skill,
        skills: ['Programming', 'Problem Solving'],
        resources: ['Beginner programming course'],
        effort: 'Several weeks',
      ),
      (
        title: 'Build practical projects',
        description:
            'Apply what you learn by building small projects, such as a simple '
            'calculator, a personal website or a basic app. Projects build '
            'real evidence of your ability.',
        category: RoadmapStepCategory.experience,
        skills: ['Programming', 'Problem Solving'],
        resources: ['Tutorial projects'],
        effort: 'Ongoing',
      ),
      (
        title: 'Learn collaboration and version control',
        description:
            'Learn Git, a tool teams use to manage code, and practice working '
            'on small team or open-source projects to develop collaboration '
            'habits.',
        category: RoadmapStepCategory.skill,
        skills: ['Version Control', 'Teamwork'],
        resources: ['Git tutorial', 'Open-source projects'],
        effort: '1–2 weeks',
      ),
      (
        title: 'Build your portfolio',
        description:
            'Showcase your projects in a simple portfolio that demonstrates '
            'what you can build. Include a few quality projects with clear '
            'explanations.',
        category: RoadmapStepCategory.portfolio,
        skills: ['Portfolio Presentation', 'Communication'],
        resources: ['Portfolio guide'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find experience',
        description:
            'Look for volunteering, freelance or small projects that let you '
            'apply your skills to real needs and build confidence.',
        category: RoadmapStepCategory.experience,
        skills: ['Communication', 'Problem Solving'],
        resources: ['Volunteering platforms'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find internships',
        description:
            'Search for internships and entry-level programs that match your '
            'current skill level and apply to several.',
        category: RoadmapStepCategory.opportunity,
        skills: ['Self-management'],
        resources: ['Internship listings'],
        effort: 'Ongoing',
      ),
      (
        title: 'Prepare for education and career',
        description:
            'Research university programs, certificates or job applications. '
            'Prepare a CV and practice for interviews or applications.',
        category: RoadmapStepCategory.application,
        skills: ['Communication', 'CV Writing'],
        resources: ['Application guides'],
        effort: 'Ongoing',
      ),
    ];
  }

  List<_Step> _medicineHealthSteps() {
    return const [
      (
        title: 'Understand healthcare careers',
        description:
            'Explore the many roles in health (medicine, nursing, allied '
            'health, public health) to find which fits your interests and '
            'strengths best.',
        category: RoadmapStepCategory.foundation,
        skills: ['Research'],
        resources: ['Healthcare career guides'],
        effort: '2–3 hours',
      ),
      (
        title: 'Strengthen science foundation',
        description:
            'Build a solid base in biology and chemistry. Focus on understanding '
            'concepts, not just memorizing facts.',
        category: RoadmapStepCategory.education,
        skills: ['Biology', 'Chemistry'],
        resources: ['Science textbooks', 'Study guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Research relevant education pathways',
        description:
            'Look into the education routes for your chosen role — from nursing '
            'diplomas to medical degrees — and note the prerequisites.',
        category: RoadmapStepCategory.education,
        skills: ['Research'],
        resources: ['University program pages'],
        effort: '3–5 hours',
      ),
      (
        title: 'Understand entry requirements',
        description:
            'Identify the grades, subjects and tests required for the paths '
            'you\'re interested in, so you can plan your studies.',
        category: RoadmapStepCategory.education,
        skills: ['Research', 'Planning'],
        resources: ['Entry requirement guides'],
        effort: '2–3 hours',
      ),
      (
        title: 'Develop study habits',
        description:
            'Health fields require strong study and time-management skills. '
            'Build habits for consistent, focused learning.',
        category: RoadmapStepCategory.skill,
        skills: ['Study Habits', 'Self-Management'],
        resources: ['Study technique guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Explore healthcare experiences',
        description:
            'Look for opportunities to observe or learn about healthcare '
            'environments, such as shadowing, talks or informational interviews.',
        category: RoadmapStepCategory.experience,
        skills: ['Communication'],
        resources: ['Job shadowing opportunities'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find volunteering opportunities',
        description:
            'Volunteer in health-related or community settings to build '
            'experience, empathy and references.',
        category: RoadmapStepCategory.opportunity,
        skills: ['Empathy', 'Communication'],
        resources: ['Volunteering listings'],
        effort: 'Ongoing',
      ),
      (
        title: 'Prepare university applications',
        description:
            'Research deadlines, prepare personal statements and gather any '
            'required documents or experiences for your applications.',
        category: RoadmapStepCategory.application,
        skills: ['Writing', 'Planning'],
        resources: ['Application help'],
        effort: 'Ongoing',
      ),
      (
        title: 'Build long-term career plan',
        description:
            'Map out the steps from education to practice for your chosen role, '
            'and revisit your plan as you learn more.',
        category: RoadmapStepCategory.career,
        skills: ['Planning', 'Self-Reflection'],
        resources: ['Career planning resources'],
        effort: '2–3 hours',
      ),
    ];
  }

  List<_Step> _engineeringSteps() {
    return const [
      (
        title: 'Understand the engineering field',
        description:
            'Research different engineering branches (mechanical, civil, '
            'electrical, software, and more) to find the one that excites you.',
        category: RoadmapStepCategory.foundation,
        skills: ['Research'],
        resources: ['Engineering field guides'],
        effort: '2–3 hours',
      ),
      (
        title: 'Strengthen mathematics and science',
        description:
            'Build strong math (algebra, geometry, calculus) and physics '
            'foundations, which support nearly all engineering paths.',
        category: RoadmapStepCategory.education,
        skills: ['Mathematics', 'Physics'],
        resources: ['Math and physics practice'],
        effort: 'Ongoing',
      ),
      (
        title: 'Explore engineering disciplines',
        description:
            'Try hands-on activities or short introductory courses in a couple '
            'of disciplines to see which fits best.',
        category: RoadmapStepCategory.foundation,
        skills: ['Research', 'Problem Solving'],
        resources: ['Intro courses', 'DIY projects'],
        effort: 'A few weeks',
      ),
      (
        title: 'Build technical skills',
        description:
            'Learn practical skills relevant to your chosen field, such as '
            'drawing, coding or using design and simulation tools.',
        category: RoadmapStepCategory.skill,
        skills: ['Technical Drawing', 'Problem Solving'],
        resources: ['Skill tutorials'],
        effort: 'Ongoing',
      ),
      (
        title: 'Complete practical projects',
        description:
            'Design and build small projects — from simple structures to '
            'electronic kits — to apply engineering thinking hands-on.',
        category: RoadmapStepCategory.experience,
        skills: ['Problem Solving', 'Design'],
        resources: ['DIY engineering kits'],
        effort: 'Ongoing',
      ),
      (
        title: 'Research education pathways',
        description:
            'Look into degree and vocational routes in engineering and note '
            'their entry requirements.',
        category: RoadmapStepCategory.education,
        skills: ['Research'],
        resources: ['University program pages'],
        effort: '3–5 hours',
      ),
      (
        title: 'Build experience',
        description:
            'Join clubs, teams or community projects where you can apply your '
            'skills and work with others.',
        category: RoadmapStepCategory.experience,
        skills: ['Teamwork', 'Communication'],
        resources: ['Student clubs'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find competitions and internships',
        description:
            'Look for design competitions, internships or apprenticeships that '
            'build real-world proof of your ability.',
        category: RoadmapStepCategory.opportunity,
        skills: ['Self-Management'],
        resources: ['Competition listings'],
        effort: 'Ongoing',
      ),
      (
        title: 'Prepare applications',
        description:
            'Prepare your CV, portfolio and applications for education or '
            'internship programs.',
        category: RoadmapStepCategory.application,
        skills: ['CV Writing', 'Communication'],
        resources: ['Application guides'],
        effort: 'Ongoing',
      ),
    ];
  }

  List<_Step> _businessSteps() {
    return const [
      (
        title: 'Define your business direction',
        description:
            'Clarify what kind of business or venture you want to pursue, and '
            'form a simple one-sentence idea of the problem it solves.',
        category: RoadmapStepCategory.foundation,
        skills: ['Idea Development'],
        resources: ['Business idea guides'],
        effort: '2–3 hours',
      ),
      (
        title: 'Understand your target market',
        description:
            'Research who would use your product or service, what they need, '
            'and who else already serves them.',
        category: RoadmapStepCategory.foundation,
        skills: ['Market Research'],
        resources: ['Market research tools'],
        effort: 'A few days',
      ),
      (
        title: 'Learn business fundamentals',
        description:
            'Learn the basics of planning, pricing, customer needs and how '
            'businesses make money.',
        category: RoadmapStepCategory.skill,
        skills: ['Business Fundamentals'],
        resources: ['Beginner business course'],
        effort: 'A few weeks',
      ),
      (
        title: 'Build a small project or experiment',
        description:
            'Test your idea with a very small, low-cost version — even just a '
            'simple prototype or a small sale to a few people.',
        category: RoadmapStepCategory.experience,
        skills: ['Problem Solving', 'Creativity'],
        resources: ['Lean startup guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Learn financial basics',
        description:
            'Understand budgeting, saving, pricing and simple bookkeeping so '
            'you can manage money responsibly.',
        category: RoadmapStepCategory.skill,
        skills: ['Finance'],
        resources: ['Finance basics course'],
        effort: 'A few weeks',
      ),
      (
        title: 'Develop marketing and sales skills',
        description:
            'Learn how to reach and communicate with potential customers, from '
            'social media to simple advertising.',
        category: RoadmapStepCategory.skill,
        skills: ['Marketing', 'Communication'],
        resources: ['Marketing guides'],
        effort: 'A few weeks',
      ),
      (
        title: 'Find mentors',
        description:
            'Connect with business owners or mentors who can give guidance and '
            'feedback on your idea.',
        category: RoadmapStepCategory.networking,
        skills: ['Networking'],
        resources: ['Mentor networks'],
        effort: 'Ongoing',
      ),
      (
        title: 'Test and improve',
        description:
            'Gather feedback on your product or service and make small, careful '
            'improvements based on what you learn.',
        category: RoadmapStepCategory.experience,
        skills: ['Problem Solving', 'Listening'],
        resources: ['Customer feedback tools'],
        effort: 'Ongoing',
      ),
      (
        title: 'Scale responsibly',
        description:
            'Once your idea works, think carefully about growing step by step '
            '— never taking unreasonable risks with money or time.',
        category: RoadmapStepCategory.career,
        skills: ['Planning', 'Business Fundamentals'],
        resources: ['Business growth guides'],
        effort: 'Ongoing',
      ),
    ];
  }

  List<_Step> _artsMediaSteps() {
    return const [
      (
        title: 'Choose your creative direction',
        description:
            'Explore different creative fields (visual arts, music, writing, '
            'film, design) to find the direction that excites you most.',
        category: RoadmapStepCategory.foundation,
        skills: ['Self-Reflection'],
        resources: ['Creative field overviews'],
        effort: '2–3 hours',
      ),
      (
        title: 'Build foundational skills',
        description:
            'Start learning the core skills of your chosen direction, such as '
            'drawing, instrument practice, writing or editing fundamentals.',
        category: RoadmapStepCategory.skill,
        skills: ['Creative Skills'],
        resources: ['Skill tutorials', 'Practice guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Practice consistently',
        description:
            'Build a regular practice routine. Progress in creative work comes '
            'from consistent, focused effort over time.',
        category: RoadmapStepCategory.skill,
        skills: ['Discipline'],
        resources: ['Practice plans'],
        effort: 'Ongoing',
      ),
      (
        title: 'Create a portfolio',
        description:
            'Collect your best work into a simple portfolio that shows your '
            'style and growth.',
        category: RoadmapStepCategory.portfolio,
        skills: ['Portfolio Presentation'],
        resources: ['Portfolio guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Publish your work',
        description:
            'Share your work — online, at small events, or with a community — '
            'to get feedback and build an audience.',
        category: RoadmapStepCategory.experience,
        skills: ['Communication', 'Resilience'],
        resources: ['Publishing platforms'],
        effort: 'Ongoing',
      ),
      (
        title: 'Collaborate',
        description:
            'Work with other creative people on projects to learn, grow and '
            'expand your skills and network.',
        category: RoadmapStepCategory.networking,
        skills: ['Collaboration', 'Teamwork'],
        resources: ['Creative communities'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find competitions and opportunities',
        description:
            'Look for competitions, exhibitions, open calls and programs that '
            'match your level.',
        category: RoadmapStepCategory.opportunity,
        skills: ['Self-Management'],
        resources: ['Competition listings'],
        effort: 'Ongoing',
      ),
      (
        title: 'Build professional connections',
        description:
            'Connect with professionals and peers in your field for guidance '
            'and opportunities.',
        category: RoadmapStepCategory.networking,
        skills: ['Networking'],
        resources: ['Networking groups'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find paid opportunities',
        description:
            'Look for commissions, small gigs or part-time creative work that '
            'match your experience and pay fairly.',
        category: RoadmapStepCategory.career,
        skills: ['Business Basics', 'Communication'],
        resources: ['Freelance guides'],
        effort: 'Ongoing',
      ),
    ];
  }

  List<_Step> _sportsSteps() {
    return const [
      (
        title: 'Define your sport and target level',
        description:
            'Clarify which sport you want to pursue and set a realistic target '
            'level you would like to reach.',
        category: RoadmapStepCategory.foundation,
        skills: ['Goal Setting'],
        resources: ['Sport pathway guides'],
        effort: '2–3 hours',
      ),
      (
        title: 'Build fundamentals',
        description:
            'Master the basic skills and rules of your sport with consistent '
            'foundational training.',
        category: RoadmapStepCategory.skill,
        skills: ['Sport Fundamentals'],
        resources: ['Fundamental drills'],
        effort: 'Ongoing',
      ),
      (
        title: 'Train consistently',
        description:
            'Build a regular, balanced training routine that develops skill, '
            'fitness and rest responsibly.',
        category: RoadmapStepCategory.skill,
        skills: ['Discipline', 'Physical Conditioning'],
        resources: ['Training plans'],
        effort: 'Ongoing',
      ),
      (
        title: 'Track your development',
        description:
            'Keep simple records of your training and performance so you can '
            'see progress over time.',
        category: RoadmapStepCategory.experience,
        skills: ['Self-Management'],
        resources: ['Progress tracking tools'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find coaching',
        description:
            'Seek out a coach or structured program to improve your technique '
            'and avoid developing bad habits.',
        category: RoadmapStepCategory.education,
        skills: ['Learning'],
        resources: ['Local clubs', 'Coaching programs'],
        effort: 'Ongoing',
      ),
      (
        title: 'Enter competitions',
        description:
            'Take part in competitions at the right level to gain experience '
            'and test your development.',
        category: RoadmapStepCategory.opportunity,
        skills: ['Resilience', 'Focus'],
        resources: ['Competition calendars'],
        effort: 'Ongoing',
      ),
      (
        title: 'Build experience and exposure',
        description:
            'Get involved in your sport\'s community, showcase your ability and '
            'learn from more experienced athletes.',
        category: RoadmapStepCategory.experience,
        skills: ['Networking'],
        resources: ['Sporting communities'],
        effort: 'Ongoing',
      ),
      (
        title: 'Create opportunities',
        description:
            'Look for trials, scholarships or development programs connected '
            'to your sport and target level.',
        category: RoadmapStepCategory.opportunity,
        skills: ['Self-Management'],
        resources: ['Trial and scholarship listings'],
        effort: 'Ongoing',
      ),
      (
        title: 'Develop backup options',
        description:
            'Plan an education or career backup that keeps your options open '
            'alongside your sporting ambitions.',
        category: RoadmapStepCategory.career,
        skills: ['Planning'],
        resources: ['Education and career planning'],
        effort: '2–4 hours',
      ),
    ];
  }

  List<_Step> _scienceSteps() {
    return const [
      (
        title: 'Choose your scientific direction',
        description:
            'Explore branches of science (biology, chemistry, physics, data '
            'and more) to find the direction that excites you.',
        category: RoadmapStepCategory.foundation,
        skills: ['Research'],
        resources: ['Science field guides'],
        effort: '2–3 hours',
      ),
      (
        title: 'Strengthen mathematics and science',
        description:
            'Build a strong foundation in math and the sciences relevant to '
            'your chosen direction.',
        category: RoadmapStepCategory.education,
        skills: ['Mathematics', 'Research'],
        resources: ['Math and science practice'],
        effort: 'Ongoing',
      ),
      (
        title: 'Build research skills',
        description:
            'Learn how to ask questions, gather information and think '
            'critically, the heart of scientific work.',
        category: RoadmapStepCategory.skill,
        skills: ['Research', 'Critical Thinking'],
        resources: ['Research skills guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Explore university pathways',
        description:
            'Research science degree programs and their entry requirements.',
        category: RoadmapStepCategory.education,
        skills: ['Research'],
        resources: ['University program pages'],
        effort: '3–5 hours',
      ),
      (
        title: 'Learn scientific communication',
        description:
            'Practice writing and explaining science clearly so you can share '
            'your work with others.',
        category: RoadmapStepCategory.skill,
        skills: ['Scientific Writing', 'Communication'],
        resources: ['Writing guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Participate in projects and competitions',
        description:
            'Take part in science fairs, clubs or research projects to build '
            'hands-on experience.',
        category: RoadmapStepCategory.experience,
        skills: ['Problem Solving', 'Teamwork'],
        resources: ['Science competitions'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find mentorship',
        description:
            'Connect with teachers, researchers or scientists who can guide '
            'your learning and opportunities.',
        category: RoadmapStepCategory.networking,
        skills: ['Networking'],
        resources: ['Mentor programs'],
        effort: 'Ongoing',
      ),
      (
        title: 'Build research experience',
        description:
            'Seek internships, lab programs or assistant roles to gain real '
            'research experience.',
        category: RoadmapStepCategory.experience,
        skills: ['Data Analysis', 'Research'],
        resources: ['Internship programs'],
        effort: 'Ongoing',
      ),
      (
        title: 'Prepare applications',
        description:
            'Prepare your CV, personal statement and applications for programs '
            'or opportunities.',
        category: RoadmapStepCategory.application,
        skills: ['CV Writing', 'Communication'],
        resources: ['Application guides'],
        effort: 'Ongoing',
      ),
    ];
  }

  List<_Step> _otherSteps() {
    return const [
      (
        title: 'Clarify your destination',
        description:
            'Take time to understand exactly what you want to achieve and why '
            'it matters to you. Research what this path involves.',
        category: RoadmapStepCategory.foundation,
        skills: ['Self-Reflection', 'Research'],
        resources: ['Career exploration guides'],
        effort: '2–3 hours',
      ),
      (
        title: 'Understand what\'s required',
        description:
            'Identify the skills, education, experience and resources that are '
            'commonly needed for your goal.',
        category: RoadmapStepCategory.foundation,
        skills: ['Research'],
        resources: ['Pathway guides'],
        effort: '2–4 hours',
      ),
      (
        title: 'Build foundational skills',
        description:
            'Start developing the core skills and knowledge your goal needs, '
            'beginning with the most accessible next step.',
        category: RoadmapStepCategory.skill,
        skills: ['Problem Solving'],
        resources: ['Skill tutorials'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find relevant education',
        description:
            'Research courses, certificates or programs that can help you '
            'build knowledge for your goal.',
        category: RoadmapStepCategory.education,
        skills: ['Research'],
        resources: ['Course listings'],
        effort: '3–5 hours',
      ),
      (
        title: 'Gain practical experience',
        description:
            'Look for projects, volunteering or small hands-on activities where '
            'you can apply what you\'re learning.',
        category: RoadmapStepCategory.experience,
        skills: ['Teamwork'],
        resources: ['Volunteering platforms'],
        effort: 'Ongoing',
      ),
      (
        title: 'Build evidence of your ability',
        description:
            'Create a simple portfolio or collection of work that shows what '
            'you can do.',
        category: RoadmapStepCategory.portfolio,
        skills: ['Portfolio Presentation'],
        resources: ['Portfolio guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Find opportunities',
        description:
            'Search for competitions, internships, programs or roles that match '
            'your level and interests.',
        category: RoadmapStepCategory.opportunity,
        skills: ['Self-Management'],
        resources: ['Opportunity listings'],
        effort: 'Ongoing',
      ),
      (
        title: 'Connect with people',
        description:
            'Reach out to people working in your field for guidance, feedback '
            'and opportunities.',
        category: RoadmapStepCategory.networking,
        skills: ['Networking', 'Communication'],
        resources: ['Networking guides'],
        effort: 'Ongoing',
      ),
      (
        title: 'Take your next step',
        description:
            'Apply for an opportunity, start a project or take one concrete '
            'action that moves you forward on your path.',
        category: RoadmapStepCategory.career,
        skills: ['Planning'],
        resources: ['Next step guides'],
        effort: 'Ongoing',
      ),
    ];
  }
}
