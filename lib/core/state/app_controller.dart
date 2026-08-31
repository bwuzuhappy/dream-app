import 'package:flutter/foundation.dart';

import '../../models/dream.dart';
import '../../models/education_path.dart';
import '../../models/enums.dart';
import '../../models/goal.dart';
import '../../models/opportunity.dart';
import '../../models/roadmap.dart';
import '../../models/roadmap_step.dart';
import '../../models/skill.dart';
import '../../models/user_profile.dart';
import '../../repositories/dream_repository.dart';
import '../../repositories/roadmap_repository.dart';
import '../../services/dream_engine/dream_engine.dart';
import '../../services/dream_engine/local_dream_engine.dart';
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
    DreamEngine? dreamEngine,
  }) : _dreamEngine = dreamEngine ?? LocalDreamEngine();  final DreamRepository _repository;
  final RoadmapRepository _roadmapRepository;
  final DreamEngine _dreamEngine;
  UserProfile? _profile;
  Dream? _dream;
  List<Goal> _goals = [];
  Roadmap? _roadmap;
  bool _loading = true;
  Object? _error;

  // ---- Getters ----

  UserProfile? get profile => _profile;
  Dream? get dream => _dream;
  List<Goal> get goals => List.unmodifiable(_goals);
  Roadmap? get roadmap => _roadmap;
  bool get loading => _loading;
  bool get hasLoaded => !_loading;
  Object? get error => _error;

  bool get isOnboarded => _profile?.onboardingCompleted ?? false;
  String get firstName => _profile?.firstName ?? '';

  /// The skills suggested alongside the current roadmap, if generated.
  List<Skill> get suggestedSkills => _plan?.skills ?? const [];

  /// The education pathways suggested alongside the current roadmap.
  List<EducationPath> get educationPaths => _plan?.educationPaths ?? const [];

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
    // A new dream invalidates any previous roadmap.
    _roadmap = null;
    _plan = null;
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
    final updated = current.copyWith(
      title: title.trim(),
      description: description,
      category: category,
      currentStage: currentStage,
      challenges: challenges,
      updatedAt: DateTime.now(),
    );
    return saveDream(updated);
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
