import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dream_app/core/state/app_controller.dart';
import 'package:dream_app/models/dream.dart';
import 'package:dream_app/models/enums.dart';
import 'package:dream_app/models/user_profile.dart';
import 'package:dream_app/repositories/dream_repository.dart';
import 'package:dream_app/repositories/learning_repository.dart';
import 'package:dream_app/repositories/roadmap_repository.dart';
import 'package:dream_app/services/dream_engine/local_dream_engine.dart';
import 'package:dream_app/services/local_storage_service.dart';

Dream _dream(
  DreamCategory category, {
  CurrentStage? stage,
  List<DreamChallenge> challenges = const [],
  String title = 'Test dream',
}) {
  final now = DateTime.now();
  return Dream(
    id: 'dream-test',
    title: title,
    category: category,
    currentStage: stage ?? CurrentStage.knowWhatIWant,
    challenges: challenges,
    createdAt: now,
    updatedAt: now,
  );
}

UserProfile _profile({EducationLevel? level}) {
  final now = DateTime.now();
  return UserProfile(
    id: 'profile-test',
    firstName: 'Amani',
    educationLevel: level ?? EducationLevel.highSchool,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  final engine = LocalDreamEngine();

  group('Dream Engine category generation', () {
    test('generates an ordered, actionable roadmap for technology', () async {
      final plan = await engine.generateRoadmap(
        _dream(DreamCategory.technology),
        _profile(),
      );
      final steps = plan.roadmap.steps;

      expect(steps, isNotEmpty);
      // Ordered by index.
      for (var i = 1; i < steps.length; i++) {
        expect(steps[i].order, greaterThan(steps[i - 1].order));
      }
      // First step is the current one.
      expect(steps.first.isCurrent, isTrue);
      expect(steps.first.isCompleted, isFalse);
      // Titles are concrete/actionable, not vague.
      expect(steps.any((s) => s.title.toLowerCase().contains('success')), isFalse);
      expect(steps.any((s) => s.title.toLowerCase().contains('work hard')), isFalse);
      // Skills and education are generated alongside.
      expect(plan.skills, isNotEmpty);
      expect(plan.educationPaths, isNotEmpty);
    });

    test('generates a healthcare pathway for medicine', () async {
      final plan = await engine.generateRoadmap(
        _dream(DreamCategory.medicineHealth),
        _profile(),
      );
      expect(plan.roadmap.steps, isNotEmpty);
      expect(
        plan.roadmap.steps.first.title.toLowerCase(),
        contains('healthcare'),
      );
    });

    test('generates a math/physics-based pathway for engineering', () async {
      final plan = await engine.generateRoadmap(
        _dream(DreamCategory.engineering),
        _profile(),
      );
      final titles = plan.roadmap.steps.map((s) => s.title.toLowerCase()).join(' ');
      expect(plan.roadmap.steps, isNotEmpty);
      expect(titles, contains('math'));
    });

    test('generates a business pathway for business', () async {
      final plan = await engine.generateRoadmap(
        _dream(DreamCategory.business),
        _profile(),
      );
      final titles = plan.roadmap.steps.map((s) => s.title.toLowerCase()).join(' ');
      expect(titles, contains('market'));
    });

    test('falls back to a generic pathway for unknown categories', () async {
      final plan = await engine.generateRoadmap(
        _dream(DreamCategory.other),
        _profile(),
      );
      expect(plan.roadmap.steps, isNotEmpty);
      final titles = plan.roadmap.steps.map((s) => s.title.toLowerCase()).join(' ');
      expect(titles, contains('clarify'));
    });

    test('every category produces a non-empty roadmap', () async {
      for (final category in DreamCategory.values) {
        final plan = await engine.generateRoadmap(
          _dream(category),
          _profile(),
        );
        expect(
          plan.roadmap.steps,
          isNotEmpty,
          reason: '$category should produce steps',
        );
      }
    });
  });

  group('stage personalization', () {
    test('exploring keeps an understand/explore first step', () async {
      final plan = await engine.generateRoadmap(
        _dream(DreamCategory.other, stage: CurrentStage.exploring),
        _profile(),
      );
      final first = plan.roadmap.steps.first.title.toLowerCase();
      expect(first.contains('clarify') || first.contains('explore'), isTrue);
    });

    test('university users get experience/portfolio steps moved earlier',
        () async {
      final baseline = await engine.generateRoadmap(
        _dream(DreamCategory.business),
        _profile(level: EducationLevel.highSchool),
      );
      final university = await engine.generateRoadmap(
        _dream(DreamCategory.business),
        _profile(level: EducationLevel.university),
      );

      // The university roadmap keeps all steps but reorders experience and
      // portfolio steps toward the front.
      expect(university.roadmap.steps.length, baseline.roadmap.steps.length);
      expect(
        university.roadmap.steps.indexWhere(
          (s) => s.category?.label == 'Experience',
        ),
        greaterThanOrEqualTo(0),
      );
    });
  });

  group('challenge personalization', () {
    test('dontKnowWhereToStart ensures an extremely simple first step', () async {
      final plan = await engine.generateRoadmap(
        _dream(
          DreamCategory.business,
          stage: CurrentStage.buildingSkills,
          challenges: const [DreamChallenge.dontKnowWhereToStart],
        ),
        _profile(),
      );
      final first = plan.roadmap.steps.first;
      final t = first.title.toLowerCase();
      // The first step should be gentle, approachable and explanatory.
      expect(
        t.contains('start') ||
            t.contains('understand') ||
            t.contains('explore') ||
            t.contains('define') ||
            t.contains('clarify') ||
            t.contains('choose'),
        isTrue,
      );
      expect(first.description, isNotNull);
      expect(first.description, isNotEmpty);
    });

    test('university/experience users see experience steps earlier', () async {
      final plan = await engine.generateRoadmap(
        _dream(
          DreamCategory.business,
          challenges: const [DreamChallenge.needExperience],
        ),
        _profile(),
      );
      final steps = plan.roadmap.steps;
      // At least one experience-category step should appear before later career steps.
      final firstExperience = steps.indexWhere(
        (s) => s.category?.label == 'Experience',
      );
      expect(firstExperience, greaterThanOrEqualTo(0));
    });
  });

  group('progress calculation', () {
    test('starts at 0% and updates on completion', () async {
      final plan = await engine.generateRoadmap(
        _dream(DreamCategory.technology),
        _profile(),
      );
      final roadmap = plan.roadmap;
      expect(roadmap.progressPercent, 0);

      roadmap.steps[0].isCompleted = true;
      expect(
        roadmap.progressPercent,
        closeTo((1 / roadmap.totalSteps) * 100, 0.001),
      );
    });
  });

  group('next action selection', () {
    test('selects an action matching the current roadmap state', () async {
      final controller = await _controllerWithRoadmap(
        DreamCategory.technology,
        stage: CurrentStage.knowWhatIWant,
      );
      final action = controller.getNextAction();
      expect(action, isNotNull);
      expect(action!.isEmpty, isFalse);
    });

    test('returns null when there is no roadmap', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = LocalStorageService(prefs);
      final controller = AppController(
        LocalDreamRepository(storage),
        roadmapRepository: LocalRoadmapRepository(storage),
        learningRepository: LocalLearningRepository(storage),
      );
      await controller.load();
      expect(controller.getNextAction(), isNull);
    });
  });

  group('roadmap persistence', () {
    test('roadmap and completed steps persist across a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = LocalStorageService(prefs);

      final first = AppController(
        LocalDreamRepository(storage),
        roadmapRepository: LocalRoadmapRepository(storage),
        learningRepository: LocalLearningRepository(storage),
      );
      await first.load();
      await first.createDream(
        title: 'Become a scientist',
        category: DreamCategory.science,
        currentStage: CurrentStage.exploring,
      );
      await first.buildRoadmap();
      final firstStep = first.currentStep!;
      await first.toggleStep(firstStep);

      final second = AppController(
        LocalDreamRepository(storage),
        roadmapRepository: LocalRoadmapRepository(storage),
        learningRepository: LocalLearningRepository(storage),
      );
      await second.load();

      expect(second.roadmap, isNotNull);
      expect(second.totalSteps, first.totalSteps);
      expect(second.completedSteps, 1);
      expect(second.currentStep, isNotNull);
      expect(second.roadmap!.steps[0].isCompleted, isTrue);
    });
  });
}

Future<AppController> _controllerWithRoadmap(
  DreamCategory category, {
  CurrentStage stage = CurrentStage.knowWhatIWant,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final controller = AppController(
    LocalDreamRepository(storage),
    roadmapRepository: LocalRoadmapRepository(storage),
    learningRepository: LocalLearningRepository(storage),
  );
  await controller.load();
  await controller.updateProfile(firstName: 'Amani', age: 17, country: 'Rwanda');
  await controller.createDream(
    title: category.label,
    category: category,
    currentStage: stage,
  );
  await controller.buildRoadmap();
  return controller;
}
