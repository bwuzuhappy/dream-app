import 'package:flutter/foundation.dart';

import '../../models/achievement.dart';
import '../../models/community.dart';
import '../../models/connection.dart';
import '../../models/course.dart';
import '../../models/dream.dart';
import '../../models/education_path.dart';
import '../../models/enums.dart';
import '../../models/goal.dart';
import '../../models/learning_module.dart';
import '../../models/learning_path.dart';
import '../../models/learning_resource.dart';
import '../../models/mentor.dart';
import '../../models/mentor_match.dart';
import '../../models/mentorship_request.dart';
import '../../models/opportunity.dart';
import '../../models/portfolio.dart';
import '../../models/project.dart';
import '../../models/roadmap.dart';
import '../../models/roadmap_step.dart';
import '../../models/skill.dart';
import '../../models/skill_progress.dart';
import '../../models/user_profile.dart';
import '../../repositories/achievement_repository.dart';
import '../../repositories/community_repository.dart';
import '../../repositories/connection_repository.dart';
import '../../repositories/course_repository.dart';
import '../../repositories/dream_repository.dart';
import '../../repositories/learning_repository.dart';
import '../../repositories/mentor_repository.dart';
import '../../repositories/portfolio_repository.dart';
import '../../repositories/project_repository.dart';
import '../../repositories/roadmap_repository.dart';
import '../../repositories/skill_progress_repository.dart';
import '../../services/education/education_engine.dart';
import '../../services/education/local_education_engine.dart';
import '../../services/education/recommended_learning_service.dart';
import '../../services/dream_engine/dream_engine.dart';
import '../../services/dream_engine/local_dream_engine.dart';
import '../../services/mentorship/mentor_engine.dart';
import '../../services/mentorship/mentor_safety_service.dart';
import '../../services/mentorship/mentorship_communication_service.dart';
import '../../services/portfolio/portfolio_service.dart';
import '../../services/portfolio/project_recommendation_service.dart';
import '../../services/skills/skill_engine.dart';
import '../../services/skills/local_skill_engine.dart';
import '../../data/demo_communities.dart';
import '../../data/demo_opportunities.dart';

/// Shared observable state for the user's profile, dream, roadmap and progress.
///
/// Screens watch this controller (via [AppScope]) so the UI updates immediately
/// when data changes — no restart required.
///
/// The Dream Engine is injected through the [DreamEngine] abstraction so a
/// backend/AI engine can replace the local generator later without touching the
/// UI.
class AppController extends ChangeNotifier {
  AppController(
    this._repository, {
    required this._roadmapRepository,
    required this._learningRepository,
    DreamEngine? dreamEngine,
    EducationEngine? educationEngine,
    CourseRepository? courseRepository,
    RecommendedLearningService? recommendations,
    SkillEngine? skillEngine,
    ProjectRepository? projectRepository,
    PortfolioRepository? portfolioRepository,
    SkillProgressRepository? skillProgressRepository,
    AchievementRepository? achievementRepository,
    PortfolioService? portfolioService,
    ProjectRecommendationService? projectRecommendations,
    MentorRepository? mentorRepository,
    CommunityRepository? communityRepository,
    ConnectionRepository? connectionRepository,
    MentorEngine? mentorEngine,
    MentorSafetyService? mentorSafetyService,
  })  : _dreamEngine = dreamEngine ?? LocalDreamEngine(),
        _educationEngine = educationEngine ?? LocalEducationEngine(),
        _courseRepository =
            courseRepository ??
            LocalCourseRepository(
              (educationEngine ?? LocalEducationEngine())
                  as LocalEducationEngine,
            ),
        _recommendations = recommendations ?? RecommendedLearningService(),
        _skillEngine = skillEngine ?? LocalSkillEngine(),
        _projectRepository = projectRepository ?? _InMemoryProjectRepository(),
        _portfolioRepository = portfolioRepository ?? _InMemoryPortfolioRepository(),
        _skillProgressRepository =
            skillProgressRepository ?? _InMemorySkillProgressRepository(),
        _achievementRepository =
            achievementRepository ?? _InMemoryAchievementRepository(),
        _portfolioService = portfolioService ?? PortfolioService(),
        _projectRecommendations =
            projectRecommendations ?? ProjectRecommendationService(),
        _mentorRepository =
            mentorRepository ?? _InMemoryMentorRepository(),
        _communityRepository =
            communityRepository ?? _InMemoryCommunityRepository(),
        _connectionRepository =
            connectionRepository ?? _InMemoryConnectionRepository(),
        _mentorEngine = mentorEngine ?? const MentorEngine(),
        _mentorSafetyService = mentorSafetyService ?? const MentorSafetyService();

  final DreamRepository _repository;
  final RoadmapRepository _roadmapRepository;
  final LearningRepository _learningRepository;
  final DreamEngine _dreamEngine;
  final EducationEngine _educationEngine;
  final CourseRepository _courseRepository;
  final RecommendedLearningService _recommendations;
  final SkillEngine _skillEngine;
  final ProjectRepository _projectRepository;
  final PortfolioRepository _portfolioRepository;
  final SkillProgressRepository _skillProgressRepository;
  final AchievementRepository _achievementRepository;
  final PortfolioService _portfolioService;
  final ProjectRecommendationService _projectRecommendations;
  final MentorRepository _mentorRepository;
  final CommunityRepository _communityRepository;
  final ConnectionRepository _connectionRepository;
  final MentorEngine _mentorEngine;
  final MentorSafetyService _mentorSafetyService;
  UserProfile? _profile;
  Dream? _dream;
  List<Goal> _goals = [];
  Roadmap? _roadmap;
  LearningPath? _learningPath;
  List<Course> _courses = const [];
  List<Skill> _skills = const [];
  List<SkillProgress> _skillProgress = const [];
  List<Project> _projects = const [];
  PortfolioPrefs _prefs = const PortfolioPrefs();
  List<Achievement> _achievements = const [];
  List<String> _educationTitles = const [];
  List<String> _savedMentorIds = const [];
  Set<String> _blockedMentorIds = const {};
  List<MentorshipRequest> _requests = const [];
  List<MentorReport> _reports = const [];
  List<CommunityMembership> _memberships = const [];
  List<Connection> _connections = const [];
  bool _loading = true;
  Object? _error;

  // ---- Getters ----

  UserProfile? get profile => _profile;
  Dream? get dream => _dream;
  List<Goal> get goals => List.unmodifiable(_goals);
  Roadmap? get roadmap => _roadmap;
  LearningPath? get learningPath => _learningPath;
  bool get loading => _loading;
  bool get hasLoaded => !_loading;
  Object? get error => _error;

  bool get isOnboarded => _profile?.onboardingCompleted ?? false;
  String get firstName => _profile?.firstName ?? '';

  /// The skills suggested alongside the current roadmap, if generated.
  List<Skill> get suggestedSkills => _plan?.skills ?? const [];

  /// The education pathways suggested alongside the current roadmap.
  List<EducationPath> get educationPaths => _plan?.educationPaths ?? const [];

  // ---- Skills & Portfolio (Batch 05) ----

  /// All skills the user is tracking for their dream, in importance order.
  List<Skill> get skills => List.unmodifiable(_skills);

  /// Skills the user has started working on (status != not started).
  List<Skill> get startedSkills => _skills.where((s) => s.isStarted).toList();

  /// Skills the user has only begun learning (status == learning). Used to be
  /// careful never to imply proficiency for courses alone.
  List<Skill> get learningSkills =>
      _skills.where((s) => s.status == SkillStatus.learning).toList();

  /// Skills the user self-assesses as practiced, built or demonstrated.
  List<Skill> get practicedSkills => _skills
      .where((s) =>
          s.status == SkillStatus.practicing ||
          s.status == SkillStatus.building ||
          s.status == SkillStatus.demonstrated)
      .toList();

  /// User's tracked skill progress records.
  List<SkillProgress> get skillProgress => List.unmodifiable(_skillProgress);

  /// The user's projects, most recently updated first.
  List<Project> get projects {
    final list = List<Project>.from(_projects);
    list.sort((a, b) {
      final aTime =
          a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime =
          b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return list;
  }

  int get completedProjects =>
      _projects.where((p) => p.status == ProjectStatus.completed).length;

  /// Maximum number of projects that can be featured in the portfolio.
  int get featuredProjectCap => PortfolioPrefs.maxFeatured;

  /// The user's portfolio preferences.
  PortfolioPrefs get portfolioPrefs => _prefs;

  /// The derived portfolio view model.
  Portfolio get portfolio =>
      _portfolioService.buildPortfolio(educationTitles: _educationTitles);

  /// Current portfolio completeness (derived; never "career readiness").
  double get portfolioCompleteness => portfolio.completeness;

  int get portfolioCompletenessPercent => portfolio.completenessPercent;

  /// The user's achievements.
  List<Achievement> get achievements => List.unmodifiable(_achievements);

  /// Project ideas recommended for the user's dream category.
  List<RecommendedProject> get recommendedProjectIdeas =>
      _projectRecommendations.recommend(_dream?.category);

  bool get hasProjects => _projects.isNotEmpty;

  bool get hasAchievements => _achievements.isNotEmpty;

  /// The exact projects selected for the public portfolio (capped at 6).
  List<Project> get featuredPortfolioProjects =>
      _portfolioService.featuredProjects(_projects);

  /// Resolves the featured skills against the preferred order.
  List<Skill> get featuredPortfolioSkills =>
      _portfolioService.featuredSkills(_skills);

  /// True once a roadmap has been built for the current dream.
  bool get hasRoadmap =>
      _roadmap != null && _roadmap!.dreamId == _dream?.id;

  DreamPlan? _plan;

  // ---- Load ----

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _profile = await _repository.getProfile();
      _dream = await _repository.getMyDream();
      final dreamId = _dream?.id;
      _goals = dreamId == null ? [] : await _repository.getGoals(dreamId);
      _roadmap = dreamId == null
          ? null
          : (await _roadmapRepository.getMyRoadmap());
      _learningPath = dreamId == null
          ? null
          : (await _learningRepository.getMyLearningPath());
      _courses = await _courseRepository.getCourses(_dream?.category);
      _skillProgress = await _skillProgressRepository.loadAll();
      _projects = await _projectRepository.loadProjects();
      _prefs = await _portfolioRepository.loadPrefs() ?? const PortfolioPrefs();
      _portfolioService.setPrefs(_prefs);
      _achievements = await _achievementRepository.loadAll();
      _savedMentorIds = await _mentorRepository.loadSavedMentorIds();
      _blockedMentorIds = (await _mentorRepository.loadBlockedMentorIds()).toSet();
      _requests = await _mentorRepository.loadRequests();
      _reports = await _mentorRepository.loadReports();
      _memberships = await _communityRepository.loadMemberships();
      _connections = await _connectionRepository.loadConnections();
      _rebuildSkills();
    } catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ---- Profile ----

  Future<UserProfile> saveProfile(UserProfile profile) async {
    final saved = await _repository.saveProfile(profile);
    _profile = saved;
    notifyListeners();
    return saved;
  }

  /// Updates profile fields and persists them.
  Future<UserProfile> updateProfile({
    required String firstName,
    int? age,
    String? country,
    EducationLevel? educationLevel,
  }) async {
    final current = _profile ?? _newProfile();
    final updated = current.copyWith(
      firstName: firstName.trim(),
      age: age,
      country: country,
      educationLevel: educationLevel,
      updatedAt: DateTime.now(),
    );
    return saveProfile(updated);
  }

  UserProfile _newProfile() {
    return UserProfile(
      id: 'profile-${DateTime.now().microsecondsSinceEpoch}',
      firstName: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Marks onboarding as complete and navigates the app into the main
  /// experience on next launch.
  Future<void> completeOnboarding() async {
    final current = _profile ?? _newProfile();
    final updated = current.copyWith(
      onboardingCompleted: true,
      updatedAt: DateTime.now(),
    );
    _profile = await saveProfile(updated);
  }

  // ---- Dream ----

  Future<Dream> saveDream(Dream dream) async {
    final saved = await _repository.saveDream(dream);
    _dream = saved;
    notifyListeners();
    return saved;
  }

  /// Creates a new dream. The roadmap is NOT generated here — it is built when
  /// the user taps "Build My Path" (see [buildRoadmap]).
  Future<Dream> createDream({
    required String title,
    String? description,
    DreamCategory? category,
    CurrentStage? currentStage,
    List<DreamChallenge> challenges = const [],
  }) async {
    final now = DateTime.now();
    final dream = Dream(
      id: 'dream-${now.microsecondsSinceEpoch}',
      title: title.trim(),
      description: description,
      category: category,
      currentStage: currentStage,
      challenges: challenges,
      createdAt: now,
      updatedAt: now,
    );
    final saved = await _repository.saveDream(dream);
    _dream = saved;
    _goals = [];
    // A new dream invalidates any previous roadmap, learning path and skills.
    _roadmap = null;
    _plan = null;
    _learningPath = null;
    _educationTitles = const [];
    _courses = await _courseRepository.getCourses(saved.category);
    _rebuildSkills();
    notifyListeners();
    return saved;
  }

  /// Updates an existing dream. Does NOT silently recreate the roadmap; see
  /// [buildRoadmap] / [regenerateRoadmap] which are explicit user actions.
  Future<Dream> updateDream({
    required String title,
    String? description,
    DreamCategory? category,
    CurrentStage? currentStage,
    List<DreamChallenge> challenges = const [],
  }) async {
    final current = _dream;
    if (current == null) return createDream(title: title);
    final categoryChanged = category != null && category != current.category;
    final updated = current.copyWith(
      title: title.trim(),
      description: description,
      category: category,
      currentStage: currentStage,
      challenges: challenges,
      updatedAt: DateTime.now(),
    );
    final saved = await saveDream(updated);
    if (categoryChanged) {
      _courses = await _courseRepository.getCourses(saved.category);
    }
    return saved;
  }

  // ---- Roadmap / Dream Engine ----

  /// True when the current roadmap's dream still matches the active dream.
  bool get roadmapMatchesDream =>
      _roadmap != null && _roadmap!.dreamId == _dream?.id;

  /// Runs the Dream Engine to build (and persist) the user's roadmap, then
  /// computes the supporting skills and education pathways.
  Future<DreamPlan> buildRoadmap() async {
    final dream = _dream;
    if (dream == null) {
      throw StateError('No dream to build a roadmap for yet.');
    }
    final plan = await _dreamEngine.generateRoadmap(dream, _profile);
    _plan = plan;
    _roadmap = await _roadmapRepository.saveRoadmap(plan.roadmap);
    _educationTitles = plan.educationPaths
        .map((p) => p.title)
        .where((t) => t.isNotEmpty)
        .toList();
    _rebuildSkills();
    notifyListeners();
    return plan;
  }

  /// Builds a fresh roadmap, replacing any previous one. The caller is
  /// responsible for confirming with the user, since completed progress may be
  /// lost (see [regenerateRoadmap]).
  Future<DreamPlan> regenerateRoadmap() async {
    await _roadmapRepository.clearRoadmap();
    _roadmap = null;
    _plan = null;
    return buildRoadmap();
  }

  // ---- Roadmap progress ----

  int get totalSteps => _roadmap?.totalSteps ?? 0;

  int get completedSteps => _roadmap?.completedSteps ?? 0;

  /// Progress percentage (0–100) derived from completed steps on the roadmap.
  /// Never hardcoded.
  double get progressPercent {
    if (_roadmap == null) return 0;
    return _roadmap!.progressPercent;
  }

  List<RoadmapStep> get completedStepsList =>
      _roadmap?.completedStepsList ?? const [];

  List<RoadmapStep> get upcomingStepsList =>
      _roadmap?.upcomingStepsList ?? const [];

  /// The single current (next incomplete) roadmap step, or null when finished.
  RoadmapStep? get currentStep => _roadmap?.currentStep;

  /// Toggles a roadmap step's completion. Completing a step automatically
  /// unlocks (marks as current) the next step, updating progress everywhere
  /// without requiring a restart.
  Future<void> toggleStep(RoadmapStep step) async {
    final roadmap = _roadmap;
    if (roadmap == null) return;

    final now = DateTime.now();
    final index = roadmap.steps.indexWhere((s) => s.id == step.id);
    if (index < 0) return;

    final newCompleted = !step.isCompleted;
    final updated = step.copyWith(
      isCompleted: newCompleted,
      completedAt: newCompleted ? now : null,
      isCurrent: !newCompleted,
    );
    roadmap.steps[index] = updated;

    // Recompute the "current" flag: exactly one step is current. It is the
    // oldest incomplete step.
    roadmap.steps.sort((a, b) => a.order.compareTo(b.order));
    RoadmapStep? nextCurrent;
    for (final s in roadmap.steps) {
      if (!s.isCompleted) {
        nextCurrent = s;
        break;
      }
    }
    bool isCurrentForStep(RoadmapStep s) => s.id == nextCurrent?.id;
    final finalized = roadmap.steps.map((s) {
      final shouldCurrent = isCurrentForStep(s);
      return s.isCurrent == shouldCurrent ? s : s.copyWith(isCurrent: shouldCurrent);
    }).toList();
    roadmap.steps = finalized;
    roadmap.updatedAt = now;

    _roadmap = await _roadmapRepository.saveRoadmap(roadmap);
    notifyListeners();
  }

  // ---- Next action / guidance ----

  /// Identifies the user's concise next action, based on the current roadmap
  /// state (their current step). Returns null when there is no roadmap or it is
  /// complete.
  String? getNextAction() {
    final step = currentStep;
    if (step == null) return null;
    return _actionFor(step);
  }

  String _actionFor(RoadmapStep step) {
    // A concise, actionable form of the current step.
    final title = step.title.toLowerCase();
    if (title.contains('understand') ||
        title.contains('explore') ||
        title.contains('research') ||
        title.contains('clarify') ||
        title.contains('define')) {
      return 'Research and understand: ${step.title}';
    }
    if (title.contains('learn') || title.contains('foundation') || title.contains('build')) {
      return 'Start working on: ${step.title}';
    }
    if (title.contains('portfolio')) {
      return 'Create your first portfolio piece';
    }
    if (title.contains('intern')) {
      return 'Find a relevant internship';
    }
    if (title.contains('application') || title.contains('prepare')) {
      return 'Prepare your application or CV';
    }
    if (title.contains('competition')) {
      return 'Find a relevant competition';
    }
    if (title.contains('scholarship') || title.contains('money') || title.contains('fund')) {
      return 'Research scholarship and funding requirements';
    }
    return step.title;
  }

  // ---- Challenge-aware guidance ----

  /// A short, encouraging guidance message specific to a challenge the user
  /// faces. Never promises outcomes.
  String? guidanceFor(DreamChallenge challenge) {
    switch (challenge) {
      case DreamChallenge.dontKnowWhereToStart:
        return 'Start here. You don\'t need to figure everything out today. '
            'Your first step is on your path below.';
      case DreamChallenge.needMoney:
        return 'Funding will matter for your journey. We\'ll help you discover '
            'scholarships, funding opportunities and affordable education '
            'pathways.';
      case DreamChallenge.needSkills:
        return 'Building skills takes time and practice. Your path prioritizes '
            'skill-building steps to get you started.';
      case DreamChallenge.needEducation:
        return 'Education can open doors. Your path includes education '
            'pathways to explore.';
      case DreamChallenge.needExperience:
        return 'Experience builds confidence. Your path includes hands-on '
            'steps to gain it.';
      case DreamChallenge.dontKnowOpportunities:
        return 'Opportunities exist for people at every stage. We\'ll surface '
            'relevant ones for you.';
      case DreamChallenge.needMentorship:
        return 'Mentors can help you move faster. Connecting with people is a '
            'step on your path.';
      case DreamChallenge.noConnections:
        return 'Connections can help. We\'ll help you discover mentors, '
            'communities and opportunities.';
      case DreamChallenge.needConfidence:
        return 'Confidence grows with small wins. Completing your first step '
            'is a great start.';
      case DreamChallenge.unsureCareer:
        return 'It\'s okay not to have it all figured out. Explore early, and '
            'your path can change as you learn more.';
      case DreamChallenge.other:
        return 'Your path can change as you learn more. Take it one step at a '
            'time.';
    }
  }

  // ---- Learning / Education Hub ----

  /// Whether a learning path exists for the current dream.
  bool get hasLearningPath =>
      _learningPath != null && _learningPath!.dreamId == _dream?.id;

  /// Courses available for the current dream's category.
  List<Course> get courses => List.unmodifiable(_courses);

  int get learningTotalModules => _learningPath?.totalModules ?? 0;

  int get learningCompletedModules => _learningPath?.completedModules ?? 0;

  /// Overall learning progress (0–100), derived from completed modules.
  double get learningProgressPercent => _learningPath?.progressPercent ?? 0;

  LearningModule? get currentLearningModule => _learningPath?.currentModule;

  /// The skills the user should learn next, based on upcoming modules.
  List<String> get recommendedSkills {
    if (_learningPath == null) return const [];
    return _recommendations.recommendSkills(_learningPath!);
  }

  /// Learning progress (0.0–1.0) for a specific skill, derived from completed
  /// modules that target that skill. This is progress, not a claim of
  /// proficiency.
  double skillLearningProgress(String skill) {
    final path = _learningPath;
    if (path == null) return 0;
    return path.skillProgress(skill);
  }

  /// Generates and persists a personalized learning path for the current dream.
  /// Requires a dream; a roadmap is optional (used as context by the engine).
  Future<LearningPath> buildLearningPath() async {
    final dream = _dream;
    if (dream == null) {
      throw StateError('No dream to build a learning path for yet.');
    }
    final path = await _educationEngine.generateLearningPath(
      dream,
      _roadmap,
      _profile,
    );
    _learningPath = await _learningRepository.saveLearningPath(path);
    notifyListeners();
    return path;
  }

  /// Builds a fresh learning path, replacing any previous one. The caller is
  /// responsible for confirming, since completed learning progress may be lost.
  Future<LearningPath> regenerateLearningPath() async {
    await _learningRepository.clearLearningPath();
    _learningPath = null;
    return buildLearningPath();
  }

  /// Marks a learning module completed (or un-completes it), unlocking the next
  /// module and updating overall + skill learning progress. Progress is always
  /// derived from completed modules — never hardcoded.
  Future<void> toggleModule(LearningModule module) async {
    final path = _learningPath;
    if (path == null) return;

    final index = path.modules.indexWhere((m) => m.id == module.id);
    if (index < 0) return;

    final newCompleted = !module.isCompleted;
    path.modules[index] = module.copyWith(isCompleted: newCompleted);
    path.modules.sort((a, b) => a.order.compareTo(b.order));
    path.updatedAt = DateTime.now();

    _learningPath = await _learningRepository.saveLearningPath(path);

    // Completing a module only promotes its skill to "learning" — never
    // beyond. Reaching practiced/built/demonstrated requires evidence (projects).
    if (newCompleted && module.skill != null && module.skill!.isNotEmpty) {
      await _onModuleCompleted(module.skill!);
    }
    notifyListeners();
  }

  /// Resets all learning progress in place. The caller (UI) must confirm first;
  /// never reset silently.
  Future<void> resetLearningPath() async {
    final path = _learningPath;
    if (path == null) return;
    for (var i = 0; i < path.modules.length; i++) {
      if (path.modules[i].isCompleted) {
        path.modules[i] = path.modules[i].copyWith(isCompleted: false);
      }
    }
    path.updatedAt = DateTime.now();
    _learningPath = await _learningRepository.saveLearningPath(path);
    notifyListeners();
  }

  /// Clears the stored learning path entirely (e.g. when swapping dreams).
  Future<void> clearLearningPath() async {
    await _learningRepository.clearLearningPath();
    _learningPath = null;
    notifyListeners();
  }

  /// Filters and searches courses by text across title, provider, skill,
  /// category and description. Optionally filtered by free/paid and level.
  List<Course> searchCourses({
    String query = '',
    bool? isFree,
    LearningLevel? level,
  }) {
    var list = List<Course>.from(_courses);
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((c) {
        return (c.title.toLowerCase().contains(q) ||
            (c.description ?? '').toLowerCase().contains(q) ||
            (c.skill ?? '').toLowerCase().contains(q) ||
            (c.category ?? '').toLowerCase().contains(q) ||
            (c.provider ?? '').toLowerCase().contains(q));
      }).toList();
    }
    if (isFree != null) {
      list = list.where((c) => c.isFree == isFree).toList();
    }
    if (level != null) {
      list = list.where((c) => c.level == level).toList();
    }
    return list;
  }

  /// Filters and searches the learning path's resources by text across title,
  /// description, skill, type and provider. Optionally filtered by free/paid
  /// and level.
  List<LearningResource> searchLearningResources({
    String query = '',
    bool? isFree,
    LearningLevel? level,
  }) {
    final path = _learningPath;
    if (path == null) return const [];
    var list = List<LearningResource>.from(path.allResources);
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((r) {
        return (r.title.toLowerCase().contains(q) ||
            (r.description ?? '').toLowerCase().contains(q) ||
            (r.provider ?? '').toLowerCase().contains(q) ||
            (r.type?.label ?? '').toLowerCase().contains(q));
      }).toList();
    }
    if (isFree != null) {
      list = list.where((r) => r.isFree == isFree).toList();
    }
    if (level != null) {
      list = list.where((r) => r.level == level).toList();
    }
    return list;
  }

  /// Recommended upcoming learning modules (current first).
  List<LearningModule> get recommendedNextModules {
    if (_learningPath == null) return const [];
    return _recommendations.recommendNextModules(_learningPath!);
  }

  /// Recommended resources, prioritizing those of the current module.
  List<LearningResource> get recommendedResources {
    if (_learningPath == null) return const [];
    return _recommendations.recommendResources(_learningPath!);
  }

  /// Recommended courses, prioritizing those that target skills to learn next.
  List<Course> get recommendedCourses {
    if (_courses.isEmpty) return const [];
    return _recommendations.recommendCourses(_courses, _learningPath);
  }

  // ---- Skills & Portfolio actions (Batch 05) ----

  /// Rebuilds the tracked skill list from the engine's recommendations, merging
  /// in the user's persisted progress. Skill *definitions* stay derived; only
  /// the user's progress is persisted against them.
  void _rebuildSkills() {
    final dream = _dream;
    if (dream == null) {
      _skills = const [];
      return;
    }
    final recommended = _skillEngine.getRecommendedSkills(dream, _roadmap);
    final progressById = {for (final p in _skillProgress) p.skillId: p};
    _skills = recommended.map((s) {
      final record = progressById[s.id];
      if (record == null) return s;
      return s.copyWith(
        progress: (record.progress / 100).clamp(0.0, 1.0),
        status: record.status,
      );
    }).toList();
  }

  /// Persists the current skill progress list, then refreshes the skill list.
  Future<void> _persistSkillProgress() async {
    await _skillProgressRepository.saveAll(_skillProgress);
    _rebuildSkills();
    notifyListeners();
  }

  SkillProgress _progressFor(String skillId, String skillName) {
    for (final p in _skillProgress) {
      if (p.skillId == skillId) return p;
    }
    return SkillProgress(skillId: skillId, skillName: skillName);
  }

  /// Sets the user's reported progress (0–100) for a skill. Clamped safely.
  Future<void> setSkillProgress({
    required String skillId,
    required String skillName,
    required int progress,
  }) async {
    final existing = _progressFor(skillId, skillName);
    existing.setProgress(progress);
    final list = List<SkillProgress>.from(_skillProgress);
    if (!list.any((p) => p.skillId == skillId)) list.add(existing);
    _skillProgress = list;
    await _persistSkillProgress();
  }

  /// Sets the user's skill [status]. Advancing beyond [SkillStatus.learning]
  /// in this way always reflects the user's own self-assessment, never an
  /// automatic consequence of completing a course.
  Future<void> setSkillStatus({
    required String skillId,
    required String skillName,
    required SkillStatus status,
  }) async {
    final existing = _progressFor(skillId, skillName);
    existing.setStatus(status);
    final list = List<SkillProgress>.from(_skillProgress);
    if (!list.any((p) => p.skillId == skillId)) list.add(existing);
    _skillProgress = list;
    await _persistSkillProgress();
  }

  /// Advances a skill to [SkillStatus.learning] when a learning module that
  /// targets it is completed. Completing a module NEVER promotes a skill beyond
  /// "learning" — that would imply proficiency without evidence.
  Future<void> _onModuleCompleted(String skillName) async {
    Skill? match;
    for (final s in _skills) {
      if (s.name == skillName) {
        match = s;
        break;
      }
    }
    final id = match?.id ?? skillName;
    final existing = _progressFor(id, skillName);
    if (existing.status.level < SkillStatus.learning.level) {
      existing.setStatus(SkillStatus.learning);
      final list = List<SkillProgress>.from(_skillProgress);
      if (!list.any((p) => p.skillId == id)) list.add(existing);
      _skillProgress = list;
      await _persistSkillProgress();
    }
  }

  /// Advances skills of a completed project toward [SkillStatus.practicing].
  /// Projects provide practice/build evidence — but never "demonstrated".
  Future<void> _onProjectStatusCompleted(String skillName) async {
    Skill? match;
    for (final s in _skills) {
      if (s.name == skillName) {
        match = s;
        break;
      }
    }
    final id = match?.id ?? skillName;
    final existing = _progressFor(id, skillName);
    if (existing.status.level < SkillStatus.practicing.level) {
      existing.setStatus(SkillStatus.practicing);
      final list = List<SkillProgress>.from(_skillProgress);
      if (!list.any((p) => p.skillId == id)) list.add(existing);
      _skillProgress = list;
      await _persistSkillProgress();
    }
  }

  // ---- Projects ----

  /// Creates a new project. Title is required; URL is validated but optional.
  /// Returns the created project, or null if validation failed.
  Future<Project?> createProject({
    required String title,
    String? description,
    List<String> skills = const [],
    ProjectStatus status = ProjectStatus.idea,
    String? url,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return null;
    if (!_portfolioService.isValidUrl(url)) return null;

    final now = DateTime.now();
    final project = Project(
      id: 'project-${now.microsecondsSinceEpoch}',
      title: trimmedTitle,
      description: description?.trim().isEmpty ?? true ? null : description!.trim(),
      skills: skills,
      status: status,
      url: (url?.trim().isNotEmpty ?? false) ? url!.trim() : null,
      createdAt: now,
      updatedAt: now,
    );
    _projects = [..._projects, project];
    await _projectRepository.saveProjects(_projects);
    notifyListeners();
    return project;
  }

  /// Updates an existing project in place. Returns true on success.
  Future<bool> updateProject(
    String id, {
    String? title,
    String? description,
    List<String>? skills,
    ProjectStatus? status,
    String? url,
  }) async {
    final index = _projects.indexWhere((p) => p.id == id);
    if (index < 0) return false;
    final current = _projects[index];
    final wasCompleted = current.status == ProjectStatus.completed;

    final newTitle = title?.trim();
    if (newTitle != null && newTitle.isEmpty) return false;
    if (!_portfolioService.isValidUrl(url ?? current.url)) return false;

    final updated = Project(
      id: current.id,
      title: newTitle ?? current.title,
      description: description != null
          ? (description.trim().isEmpty ? null : description.trim())
          : current.description,
      skills: skills ?? current.skills,
      status: status ?? current.status,
      url: url != null
          ? (url.trim().isEmpty ? null : url.trim())
          : current.url,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
    );
    _projects[index] = updated;
    await _projectRepository.saveProjects(_projects);

    // A project reaching completed promotes its skills to practicing.
    if (!wasCompleted && updated.status == ProjectStatus.completed) {
      for (final name in updated.skills) {
        await _onProjectStatusCompleted(name);
      }
    }
    notifyListeners();
    return true;
  }

  /// Deletes a project. The caller (UI) MUST confirm with the user first;
  /// projects are never removed silently. Also removes it from the portfolio.
  Future<void> deleteProject(String id) async {
    _projects = _projects.where((p) => p.id != id).toList();
    await _projectRepository.saveProjects(_projects);

    if (_prefs.featuredProjectIds.contains(id)) {
      final updated = _prefs.copyWithFeaturedRemoved(id);
      await _savePrefs(updated);
    }
    notifyListeners();
  }

  // ---- Portfolio ----

  /// Persists updated portfolio preferences and refreshes the portfolio view.
  Future<void> _savePrefs(PortfolioPrefs prefs) async {
    _prefs = prefs;
    _portfolioService.setPrefs(prefs);
    await _portfolioRepository.savePrefs(prefs);
    notifyListeners();
  }

  /// Saves headline and bio (sections of the portfolio).
  Future<void> updatePortfolioCopy({
    String? headline,
    String? bio,
  }) async {
    final result = _portfolioService.validateCopy(
      headline: headline ?? _prefs.headline ?? '',
      bio: bio ?? _prefs.bio ?? '',
    );
    if (!result.headlineOk || !result.bioOk) return;
    await _savePrefs(
      PortfolioPrefs(
        headline: headline ?? _prefs.headline,
        bio: bio ?? _prefs.bio,
        featuredSkillIds: _prefs.featuredSkillIds,
        featuredProjectIds: _prefs.featuredProjectIds,
        showEducation: _prefs.showEducation,
        showAchievements: _prefs.showAchievements,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Toggles whether a skill is featured in the portfolio.
  Future<void> toggleFeaturedSkill(String skillId) async {
    final updated = _prefs.copyWith(
      featuredSkillIds: _portfolioService.toggleFeaturedSkill(
        skillId,
        _prefs.featuredSkillIds,
      ),
    );
    await _savePrefs(updated);
  }

  /// Adds a project to the featured set (capped at 6). Returns the new featured
  /// count so the UI can inform the user when the cap is reached.
  Future<int> featureProject(String projectId) async {
    final next = _portfolioService.selectFeaturedProject(
      projectId,
      _prefs.featuredProjectIds,
    );
    if (next.length == _prefs.featuredProjectIds.length &&
        !next.contains(projectId)) {
      return next.length;
    }
    await _savePrefs(_prefs.copyWith(featuredProjectIds: next));
    return next.length;
  }

  /// Removes a project from the featured set.
  Future<void> unfeatureProject(String projectId) async {
    await _savePrefs(
      _prefs.copyWith(
        featuredProjectIds: _portfolioService.deselectFeaturedProject(
          projectId,
          _prefs.featuredProjectIds,
        ),
      ),
    );
  }

  /// Toggles whether education is shown in the public portfolio.
  Future<void> setShowEducation(bool value) async {
    await _savePrefs(_prefs.copyWith(showEducation: value));
  }

  /// Toggles whether achievements are shown in the public portfolio.
  Future<void> setShowAchievements(bool value) async {
    await _savePrefs(_prefs.copyWith(showAchievements: value));
  }

  /// Publishes the portfolio. Placeholder for public hosting (out of scope for
  /// this batch); returns honest status rather than a fake success.
  Future<PortfolioPublishResult> publishPortfolio() {
    return _portfolioService.publishPortfolio();
  }

  /// Whether a URL string is valid (empty allowed, no HTTPS requirement).
  bool isValidUrl(String? value) => _portfolioService.isValidUrl(value);

  // ---- Achievements ----

  /// Adds an achievement. URL optional but validated when provided.
  Future<Achievement?> addAchievement({
    required String title,
    String? description,
    String? url,
    DateTime? date,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return null;
    if (!_portfolioService.isValidUrl(url)) return null;
    final now = DateTime.now();
    final achievement = Achievement(
      id: 'achievement-${now.microsecondsSinceEpoch}',
      title: trimmed,
      description: description?.trim().isEmpty ?? true ? null : description!.trim(),
      url: (url?.trim().isNotEmpty ?? false) ? url!.trim() : null,
      date: date,
      createdAt: now,
    );
    _achievements = [..._achievements, achievement];
    await _achievementRepository.saveAll(_achievements);
    notifyListeners();
    return achievement;
  }

  /// Deletes an achievement. The caller MUST confirm first (never silent).
  Future<void> deleteAchievement(String id) async {
    _achievements = _achievements.where((a) => a.id != id).toList();
    await _achievementRepository.saveAll(_achievements);
    notifyListeners();
  }

  // ---- Mentorship & Communities (Batch 06) ----

  // Mentorship helpers
  MentorMatchContext get _matchContext {
    final skills = _skills.map((s) => s.name).toList();
    return MentorMatchContext(
      dream: _dream?.title,
      dreamCategory: _dream?.category,
      targetSkills: skills,
      careerInterests: skills,
      country: _profile?.country,
    );
  }

  /// The user's matched mentors, ordered by match strength (blocked excluded).
  List<MentorMatch> get recommendedMentors =>
      _mentorEngine.getRecommendedMentors(
        _matchContext,
        blockedMentorIds: _blockedMentorIds,
      );

  /// All discoverable demo mentors (blocked excluded).
  List<Mentor> get allMentors =>
      _mentorEngine.discoverableMentors(_blockedMentorIds);

  /// Searches mentors by text, returning matches (blocked excluded).
  List<MentorMatch> searchMentors(String query) {
    return _mentorEngine.searchMentors(
      query,
      blockedMentorIds: _blockedMentorIds,
      context: _matchContext,
    );
  }

  /// Filters mentors by field and/or verified-only.
  List<Mentor> filterMentors({String? field, bool verifiedOnly = false}) {
    return _mentorEngine.filterMentors(
      allMentors,
      field: field,
      verifiedOnly: verifiedOnly,
    );
  }

  /// Fields available for mentor filtering.
  List<String> get mentorFields => _mentorEngine.availableFields;

  /// Resolves a mentor by id; null when blocked or unknown.
  Mentor? mentorById(String id) =>
      _mentorEngine.getMentor(id, blockedMentorIds: _blockedMentorIds);

  /// The match (score + reasons + strength) for one mentor, if discoverable.
  MentorMatch? matchForMentor(String id) {
    final mentor = mentorById(id);
    if (mentor == null) return null;
    return _mentorEngine.matchMentor(mentor, _matchContext);
  }

  bool get hasSavedMentors => _savedMentorIds.isNotEmpty;
  List<String> get savedMentorIds => List.unmodifiable(_savedMentorIds);

  bool isMentorSaved(String id) => _savedMentorIds.contains(id);

  /// Saves/unsaves a mentor to the user's saved list.
  Future<void> toggleSaveMentor(String id) async {
    if (_savedMentorIds.contains(id)) {
      _savedMentorIds = _savedMentorIds.where((m) => m != id).toList();
    } else {
      _savedMentorIds = [..._savedMentorIds, id];
    }
    await _mentorRepository.saveSavedMentorIds(_savedMentorIds);
    _syncConnectionsFromMentorData();
    notifyListeners();
  }

  bool isMentorBlocked(String id) => _blockedMentorIds.contains(id);

  /// Blocks a mentor, removing them from discovery and recommendations. Persisted.
  Future<void> blockMentor(String id) async {
    if (_blockedMentorIds.contains(id)) return;
    _blockedMentorIds = {..._blockedMentorIds, id};
    _savedMentorIds = _savedMentorIds.where((m) => m != id).toList();
    await _mentorRepository.saveSavedMentorIds(_savedMentorIds);
    await _mentorRepository.saveBlockedMentorIds(_blockedMentorIds.toList());
    _syncConnectionsFromMentorData();
    notifyListeners();
  }

  /// Unblocks a mentor (they reappear in discovery).
  Future<void> unblockMentor(String id) async {
    if (!_blockedMentorIds.contains(id)) return;
    _blockedMentorIds = _blockedMentorIds.where((m) => m != id).toSet();
    await _mentorRepository.saveBlockedMentorIds(_blockedMentorIds.toList());
    notifyListeners();
  }

  // Mentorship requests

  List<MentorshipRequest> get mentorshipRequests {
    final list = List<MentorshipRequest>.from(_requests);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Pending (awaiting response) requests, most recent first.
  List<MentorshipRequest> get pendingRequests => mentorshipRequests
      .where((r) => r.status == MentorshipRequestStatus.pending)
      .toList();

  /// The earliest request window where the user should be safe to assume a
  /// list without ever claiming acceptance.
  bool get hasPendingRequests => pendingRequests.isNotEmpty;

  bool hasRequestForMentor(String mentorId) =>
      _requests.any((r) => r.mentorId == mentorId);

  /// The outstanding/pending request for a mentor, if any.
  MentorshipRequest? pendingRequestForMentor(String mentorId) {
    for (final r in _requests) {
      if (r.mentorId == mentorId && r.status == MentorshipRequestStatus.pending) {
        return r;
      }
    }
    return null;
  }

  int get maxRequestMessageLength => MentorSafetyService.maxRequestMessageLength;

  /// Whether the user is eligible to request [mentor].
  bool canRequestMentor(Mentor mentor) =>
      _mentorSafetyService.canRequestMentor(mentor) &&
      !isMentorBlocked(mentor.id);

  /// Sends a mentorship request. Returns the created request, or null if the
  /// message is invalid, already pending, or the mentor is blocked.
  Future<MentorshipRequest?> sendMentorshipRequest({
    required Mentor mentor,
    required String message,
  }) async {
    if (!canRequestMentor(mentor)) return null;
    if (hasRequestForMentor(mentor.id)) return null;
    final request = _mentorSafetyService.createRequest(
      mentor: mentor,
      message: message,
      userId: _profile?.id,
    );
    if (request == null) return null;
    _requests = [..._requests, request];
    await _mentorRepository.saveRequests(_requests);
    _syncConnectionsFromMentorData();
    notifyListeners();
    return request;
  }

  /// Advances a request status (e.g. accept/decline/cancel/complete).
  Future<void> updateRequestStatus(String id, MentorshipRequestStatus status) async {
    final index = _requests.indexWhere((r) => r.id == id);
    if (index < 0) return;
    final updated = _requests[index].copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    _requests[index] = updated;
    await _mentorRepository.saveRequests(_requests);
    _syncConnectionsFromMentorData();
    notifyListeners();
  }

  /// Cancels a pending request (the user withdraws it).
  Future<void> cancelMentorshipRequest(String id) =>
      updateRequestStatus(id, MentorshipRequestStatus.cancelled);

  /// Reports a mentor (requires confirmation handled by the UI). The report
  /// never contains reporter identity.
  Future<void> reportMentor({
    required String mentorId,
    required String reason,
    String? details,
  }) async {
    final now = DateTime.now();
    _reports = [
      ..._reports,
      MentorReport(
        mentorId: mentorId,
        reason: reason,
        details: details,
        createdAt: now,
      ),
    ];
    await _mentorRepository.saveReports(_reports);
    notifyListeners();
  }

  bool get hasSubmittedReports => _reports.isNotEmpty;

  /// Always: reporting requires confirmation before submitting.
  bool get reportRequiresConfirmation =>
      _mentorSafetyService.reportRequiresConfirmation();

  bool get canRequestMentorship =>
      _savedMentorIds.isNotEmpty || pendingRequests.isNotEmpty;

  // Communities

  /// All discoverable demo communities.
  List<Community> get allCommunities => DemoCommunities.all;

  List<Community> searchCommunities(String query) {
    final q = query.trim().toLowerCase();
    final list = q.isEmpty
        ? DemoCommunities.all
        : DemoCommunities.all
              .where((c) => c.searchText.contains(q))
              .toList();
    return list;
  }

  /// Filters communities by optional field/category text.
  List<Community> filterCommunities({String? field}) {
    var list = DemoCommunities.all;
    if (field != null && field.trim().isNotEmpty) {
      final f = field.trim().toLowerCase();
      list = list.where((c) => (c.field ?? '').toLowerCase() == f).toList();
    }
    return list;
  }

  Community? communityById(String id) {
    for (final c in DemoCommunities.all) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Distinct fields present in communities (for filter chips).
  List<String> get communityFields {
    final fields = <String>{};
    for (final c in DemoCommunities.all) {
      if (c.field != null && c.field!.isNotEmpty) fields.add(c.field!);
    }
    return fields.toList()..sort();
  }

  // Memberships

  /// The user's active (joined) memberships.
  List<CommunityMembership> get joinedMemberships =>
      _memberships.where((m) => m.status == CommunityMembershipStatus.joined).toList();

  bool isCommunityJoined(String communityId) =>
      _memberships.any((m) =>
          m.communityId == communityId &&
          m.status == CommunityMembershipStatus.joined);

  bool get hasJoinedMemberships => joinedMemberships.isNotEmpty;

  /// Joins a community. Joining is local-only for this batch.
  Future<void> joinCommunity(Community community) async {
    if (isCommunityJoined(community.id)) return;
    final now = DateTime.now();
    _memberships = [
      ..._memberships.where((m) => m.communityId != community.id),
      CommunityMembership(
        id: 'membership-${now.microsecondsSinceEpoch}',
        communityId: community.id,
        communityName: community.name,
        userId: _profile?.id,
        status: CommunityMembershipStatus.joined,
        joinedAt: now,
      ),
    ];
    await _communityRepository.saveMemberships(_memberships);
    _syncConnectionsFromMentorData();
    notifyListeners();
  }

  /// Leaves a community.
  Future<void> leaveCommunity(String communityId) async {
    final index = _memberships.indexWhere((m) => m.communityId == communityId);
    if (index < 0 || _memberships[index].status != CommunityMembershipStatus.joined) {
      return;
    }
    _memberships[index] = _memberships[index]..status = CommunityMembershipStatus.left;
    await _communityRepository.saveMemberships(_memberships);
    _syncConnectionsFromMentorData();
    notifyListeners();
  }

  // Connections

  List<Connection> get connections => _connections;

  List<Connection> get mentorConnections =>
      _connections.where((c) => c.type == ConnectionType.mentor).toList();

  List<Connection> get communityConnections =>
      _connections.where((c) => c.type == ConnectionType.community).toList();

  bool get hasConnections => _connections.isNotEmpty;

  /// Rebuilds the "My Connections" list from the underlying saved mentors,
  /// accepted/completed mentorship requests, and joined communities. Keeps the
  /// connection list in sync without manual bookkeeping.
  void _syncConnectionsFromMentorData() {
    final list = <Connection>[];
    for (final id in _savedMentorIds) {
      final mentor = mentorById(id);
      if (mentor != null) {
        list.add(Connection(
          id: 'conn-mentor-$id',
          type: ConnectionType.mentor,
          targetId: id,
          targetName: mentor.displayName,
          createdAt: DateTime.now(),
        ));
      }
    }
    for (final m in joinedMemberships) {
      final community = communityById(m.communityId);
      list.add(Connection(
        id: 'conn-community-${m.communityId}',
        type: ConnectionType.community,
        targetId: m.communityId,
        targetName: community?.name ?? m.communityName,
        createdAt: m.joinedAt,
      ));
    }
    _connections = list;
    // Fire-and-forget persistence; failures are non-fatal here.
    _connectionRepository.saveConnections(_connections);
  }

  /// The placeholder returned by the communication service.
  String get mentorshipMessagingNote => MentorshipCommunicationService.placeholderMessage;

  // ---- Goals (legacy, retained for compatibility) ----

  int get totalMilestones => _goals.length;

  int get completedMilestones => _goals.where((g) => g.isCompleted).length;

  List<Goal> get completedGoals =>
      _goals.where((g) => g.isCompleted).toList();

  List<Goal> get upcomingGoals =>
      _goals.where((g) => !g.isCompleted).toList();

  Goal? get currentMilestone {
    for (final goal in _goals) {
      if (!goal.isCompleted) return goal;
    }
    return null;
  }

  Future<void> toggleGoal(Goal goal) async {
    final now = DateTime.now();
    final updated = goal.copyWith(
      isCompleted: !goal.isCompleted,
      completedAt: goal.isCompleted ? null : now,
    );
    final index = _goals.indexWhere((g) => g.id == updated.id);
    if (index >= 0) {
      _goals[index] = updated;
    }
    await _repository.saveGoals(_goals);
    notifyListeners();
  }

  // ---- Opportunities ----

  /// The discoverable opportunity source. Currently sample data; later this
  /// will be an injected API-backed service.
  List<Opportunity> get opportunities => DemoOpportunities.all;

  List<Opportunity> searchOpportunities({
    String query = '',
    OpportunityType? type,
  }) {
    var list = opportunities;
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((o) {
        return o.title.toLowerCase().contains(q) ||
            o.organization.toLowerCase().contains(q) ||
            (o.category ?? '').toLowerCase().contains(q) ||
            (o.location ?? '').toLowerCase().contains(q);
      }).toList();
    }
    if (type != null) {
      list = list.where((o) => o.type == type).toList();
    }
    return list;
  }

  // ---- Recommended next step (kept for compatibility with any remaining
  //      goal-based callers). ----

  ({String title, String reason, String action})? nextStep() {
    final dream = _dream;
    if (dream == null) return null;
    final action = getNextAction();
    if (action != null) {
      return (
        title: action,
        reason: 'This is your next step on the path to "${dream.title}".',
        action: 'Continue Journey',
      );
    }
    final step = currentStep;
    if (step != null) {
      return (
        title: step.title,
        reason: 'Your journey continues with your current step.',
        action: 'Continue Journey',
      );
    }
    if (!hasRoadmap) {
      return (
        title: 'Build your path',
        reason: 'Turn your ambition into achievable steps.',
        action: 'Build My Path',
      );
    }
    return (
      title: 'Review your journey',
      reason: 'You\'ve completed your current roadmap. Well done.',
      action: 'View My Path',
    );
  }
}

/// In-memory [ProjectRepository] used when no repository is injected (e.g. in
/// widget tests that build a bare controller). Isolated and non-throwing.
class _InMemoryProjectRepository implements ProjectRepository {
  List<Project> _projects = const [];

  @override
  Future<List<Project>> loadProjects() async => _projects;

  @override
  Future<List<Project>> saveProjects(List<Project> projects) async {
    _projects = projects;
    return projects;
  }
}

/// In-memory [PortfolioRepository] used when no repository is injected.
class _InMemoryPortfolioRepository implements PortfolioRepository {
  PortfolioPrefs? _prefs;

  @override
  Future<PortfolioPrefs?> loadPrefs() async => _prefs;

  @override
  Future<PortfolioPrefs> savePrefs(PortfolioPrefs prefs) async {
    _prefs = prefs;
    return prefs;
  }

  @override
  Future<void> clearPrefs() async {
    _prefs = null;
  }
}

/// In-memory [SkillProgressRepository] used when no repository is injected.
class _InMemorySkillProgressRepository implements SkillProgressRepository {
  List<SkillProgress> _progress = const [];

  @override
  Future<List<SkillProgress>> loadAll() async => _progress;

  @override
  Future<void> saveAll(List<SkillProgress> progress) async {
    _progress = progress;
  }
}

/// In-memory [AchievementRepository] used when no repository is injected.
class _InMemoryAchievementRepository implements AchievementRepository {
  List<Achievement> _achievements = const [];

  @override
  Future<List<Achievement>> loadAll() async => _achievements;

  @override
  Future<List<Achievement>> saveAll(List<Achievement> achievements) async {
    _achievements = achievements;
    return achievements;
  }
}

/// In-memory [MentorRepository] used when no repository is injected.
class _InMemoryMentorRepository implements MentorRepository {
  List<String> _saved = const [];
  List<String> _blocked = const [];
  List<MentorshipRequest> _requests = const [];
  List<MentorReport> _reports = const [];

  @override
  Future<List<String>> loadSavedMentorIds() async => _saved;

  @override
  Future<void> saveSavedMentorIds(List<String> ids) async => _saved = ids;

  @override
  Future<List<String>> loadBlockedMentorIds() async => _blocked;

  @override
  Future<void> saveBlockedMentorIds(List<String> ids) async => _blocked = ids;

  @override
  Future<List<MentorshipRequest>> loadRequests() async => _requests;

  @override
  Future<List<MentorshipRequest>> saveRequests(
    List<MentorshipRequest> requests,
  ) async {
    _requests = requests;
    return requests;
  }

  @override
  Future<List<MentorReport>> loadReports() async => _reports;

  @override
  Future<List<MentorReport>> saveReports(List<MentorReport> reports) async {
    _reports = reports;
    return reports;
  }
}

/// In-memory [CommunityRepository] used when no repository is injected.
class _InMemoryCommunityRepository implements CommunityRepository {
  List<CommunityMembership> _memberships = const [];

  @override
  Future<List<CommunityMembership>> loadMemberships() async => _memberships;

  @override
  Future<List<CommunityMembership>> saveMemberships(
    List<CommunityMembership> memberships,
  ) async {
    _memberships = memberships;
    return memberships;
  }
}

/// In-memory [ConnectionRepository] used when no repository is injected.
class _InMemoryConnectionRepository implements ConnectionRepository {
  List<Connection> _connections = const [];

  @override
  Future<List<Connection>> loadConnections() async => _connections;

  @override
  Future<List<Connection>> saveConnections(List<Connection> connections) async {
    _connections = connections;
    return connections;
  }
}
