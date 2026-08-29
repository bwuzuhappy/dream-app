import 'package:flutter/foundation.dart';

import '../../models/dream.dart';
import '../../models/enums.dart';
import '../../models/goal.dart';
import '../../models/opportunity.dart';
import '../../models/user_profile.dart';
import '../../repositories/dream_repository.dart';
import '../../data/demo_opportunities.dart';

/// The standard roadmap milestones generated for a new dream.
///
/// Only the first milestone is marked complete after onboarding; nothing is
/// fabricated beyond that.
class DefaultRoadmap {
  DefaultRoadmap._();

  static List<({GoalCategory category, String title, String? description})>
      steps() {
    return const [
      (
        category: GoalCategory.career,
        title: 'Understand your goal',
        description: 'Clarify exactly what you want to achieve and why.',
      ),
      (
        category: GoalCategory.skill,
        title: 'Build the right skills',
        description: 'Identify and start developing the skills your dream needs.',
      ),
      (
        category: GoalCategory.education,
        title: 'Find education opportunities',
        description: 'Explore courses, programs and qualifications that fit.',
      ),
      (
        category: GoalCategory.experience,
        title: 'Gain experience',
        description: 'Get hands-on through projects, volunteering or practice.',
      ),
      (
        category: GoalCategory.opportunity,
        title: 'Find internships',
        description: 'Land opportunities that build real-world proof of ability.',
      ),
      (
        category: GoalCategory.portfolio,
        title: 'Build your portfolio',
        description: 'Showcase your work to stand out to programs and employers.',
      ),
      (
        category: GoalCategory.networking,
        title: 'Connect with mentors',
        description: 'Find people who can guide and open doors for you.',
      ),
      (
        category: GoalCategory.career,
        title: 'Launch your career',
        description: 'Turn your skills and experience into a concrete next step.',
      ),
    ];
  }
}

/// Shared observable state for the user's profile, dream and goals.
///
/// Screens watch this controller (via [AppScope]) so the UI updates
/// immediately when data changes — no restart required.
class AppController extends ChangeNotifier {
  AppController(this._repository);

  final DreamRepository _repository;

  UserProfile? _profile;
  Dream? _dream;
  List<Goal> _goals = [];
  bool _loading = true;
  Object? _error;

  // ---- Getters ----

  UserProfile? get profile => _profile;
  Dream? get dream => _dream;
  List<Goal> get goals => List.unmodifiable(_goals);
  bool get loading => _loading;
  bool get hasLoaded => !_loading;
  Object? get error => _error;

  bool get isOnboarded => _profile?.onboardingCompleted ?? false;
  String get firstName => _profile?.firstName ?? '';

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

  /// Creates a new dream and seeds the standard roadmap.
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
    _goals = await _seedRoadmap(saved.id);
    notifyListeners();
    return saved;
  }

  Future<List<Goal>> _seedRoadmap(String dreamId) async {
    final now = DateTime.now();
    final steps = DefaultRoadmap.steps();
    final goals = <Goal>[];
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      goals.add(
        Goal(
          id: 'goal-$dreamId-$i',
          dreamId: dreamId,
          title: step.title,
          description: step.description,
          category: step.category,
          isCompleted: i == 0, // First milestone complete after onboarding.
          order: i,
          createdAt: now,
          completedAt: i == 0 ? now : null,
        ),
      );
    }
    await _repository.saveGoals(goals);
    return goals;
  }

  /// Updates an existing dream and its roadmap if needed.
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

  // ---- Goals / Progress ----

  int get totalMilestones => _goals.length;

  int get completedMilestones => _goals.where((g) => g.isCompleted).length;

  /// Progress percentage (0–100), derived from completed milestones. Never
  /// hardcoded.
  double get progressPercent {
    if (_goals.isEmpty) return 0;
    return (completedMilestones / _goals.length) * 100;
  }

  List<Goal> get completedGoals =>
      _goals.where((g) => g.isCompleted).toList();

  List<Goal> get upcomingGoals =>
      _goals.where((g) => !g.isCompleted).toList();

  /// The oldest incomplete milestone, if any.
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

  // ---- Recommended next step (simple local rule, NOT AI) ----

  /// A simple, category-based recommendation for the user's next step.
  ///
  /// This is a local heuristic so the Home screen has real content; it will be
  /// replaced by the Dream Engine in a later batch. It never claims to be AI.
  ({String title, String reason, String action})? nextStep() {
    final dream = _dream;
    if (dream == null) return null;

    final incomplete = currentMilestone;
    if (incomplete != null) {
      return (
        title: incomplete.title,
        reason: 'This is your next milestone on the path to "${dream.title}".',
        action: 'View My Path',
      );
    }

    // Fallback category-based hint.
    final category = dream.category;
    if (category == null) return null;
    switch (category) {
      case DreamCategory.technology:
      case DreamCategory.science:
      case DreamCategory.engineering:
        return (
          title: 'Strengthen your mathematics foundation',
          reason:
              'Strong mathematics can be useful for your ${category.label.toLowerCase()} pathway.',
          action: 'Explore Resources',
        );
      case DreamCategory.business:
      case DreamCategory.finance:
        return (
          title: 'Learn the basics of business and finance',
          reason:
              'Foundational business knowledge supports nearly every career path.',
          action: 'Explore Resources',
        );
      case DreamCategory.medicineHealth:
        return (
          title: 'Explore health science fundamentals',
          reason:
              'Understanding biology and health basics lays a strong base for medicine.',
          action: 'Explore Resources',
        );
      default:
        return (
          title: 'Research your dream career',
          reason:
              'Learning what the field involves helps you take a confident first step.',
          action: 'Explore Resources',
        );
    }
  }
}
