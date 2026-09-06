import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dream_app/app.dart';
import 'package:dream_app/core/constants/app_strings.dart';
import 'package:dream_app/core/state/app_controller.dart';
import 'package:dream_app/core/state/app_scope.dart';
import 'package:dream_app/models/enums.dart';
import 'package:dream_app/repositories/dream_repository.dart';
import 'package:dream_app/repositories/learning_repository.dart';
import 'package:dream_app/repositories/roadmap_repository.dart';
import 'package:dream_app/services/local_storage_service.dart';

/// Builds a clean AppController backed by throwaway in-memory storage.
Future<AppController> _newController() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final controller = AppController(
    LocalDreamRepository(storage),
    roadmapRepository: LocalRoadmapRepository(storage),
    learningRepository: LocalLearningRepository(storage),
  );
  await controller.load();
  return controller;
}

/// Pumps the app with a ready controller on a tall viewport so full-screen
/// onboarding content is tappable without scrolling.
Future<void> _pumpApp(WidgetTester tester, AppController controller) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(DreamApp(controller: controller));
  await tester.pumpAndSettle();
}

/// Drives the 4-screen onboarding flow: Welcome → Profile → Dream → Complete,
/// then builds the roadmap.
Future<void> _completeOnboarding(WidgetTester tester) async {
  // Welcome → Profile.
  await tester.tap(find.text(AppStrings.startMyJourney));
  await tester.pumpAndSettle();

  await tester.enterText(
    find.widgetWithText(TextFormField, AppStrings.firstNameLabel),
    'Amani',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, AppStrings.ageLabel),
    '17',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, AppStrings.countryLabel),
    'Rwanda',
  );
  await tester.tap(find.byType(DropdownButtonFormField<EducationLevel>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('High School').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.next));
  await tester.pumpAndSettle();

  // Profile → Dream setup.
  await tester.enterText(
    find.widgetWithText(TextFormField, AppStrings.dreamInputLabel),
    'Become a software engineer',
  );
  await tester.tap(find.textContaining('Technology'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.done));
  await tester.pumpAndSettle();

  // Dream setup → Complete.
  expect(find.text(AppStrings.completeTitle), findsOneWidget);
  await tester.tap(find.text(AppStrings.buildMyPath));
  await tester.pumpAndSettle();

  // Build the roadmap so the main app has a path.
  final controller = AppScope.of(tester.element(find.text('My Dream')));
  await controller.buildRoadmap();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('First launch shows the welcome onboarding screen', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);

    expect(find.text(AppStrings.startMyJourney), findsOneWidget);
  });

  testWidgets('Onboarding lands on the 5-tab main app', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);
    await _completeOnboarding(tester);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Dream'), findsOneWidget);
    expect(find.text('Opportunities'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches between tabs', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);
    await _completeOnboarding(tester);

    await tester.tap(find.text('My Dream'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.yourPath), findsOneWidget);

    await tester.tap(find.text('Opportunities'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.discoverOpportunities), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.overallProgress), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.comingSoon), findsNWidgets(2));
  });

  testWidgets('Roadmap progress derives from completed steps', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);
    await _completeOnboarding(tester);

    expect(controller.totalSteps, 9); // technology template
    expect(controller.progressPercent, 0);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 9 steps completed'), findsOneWidget);

    // Complete the first (current) step from the Progress screen.
    final first = controller.currentStep;
    expect(first, isNotNull);
    await controller.toggleStep(first!);
    await tester.pumpAndSettle();

    expect(controller.completedSteps, 1);
    expect(controller.progressPercent, (1 / 9) * 100);
    expect(controller.currentStep, isNotNull);
    expect(controller.currentStep!.order, 1);
  });

  testWidgets('Completing a step unlocks the next step', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);
    await _completeOnboarding(tester);

    final step0 = controller.roadmap!.steps[0];
    final step1 = controller.roadmap!.steps[1];
    expect(step0.isCurrent, isTrue);
    expect(step1.isCurrent, isFalse);

    await controller.toggleStep(step0);
    final unlockedStep1 = controller.roadmap!.steps[1];
    expect(controller.roadmap!.steps[0].isCompleted, isTrue);
    expect(unlockedStep1.isCurrent, isTrue);
    expect(controller.currentStep!.id, step1.id);
  });

  testWidgets('My Dream tab shows the ambition and its path', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);
    await _completeOnboarding(tester);

    await tester.tap(find.text('My Dream'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Become a software engineer'), findsWidgets);
    expect(find.text(AppStrings.yourPath), findsOneWidget);
    expect(find.text(AppStrings.viewFullRoadmap), findsOneWidget);
  });

  testWidgets('Opportunities can be searched and filtered', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);
    await _completeOnboarding(tester);

    await tester.tap(find.text('Opportunities'));
    await tester.pumpAndSettle();
    expect(find.text('STEM Scholarship'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'mentor');
    await tester.pumpAndSettle();
    expect(find.text('Career Mentorship'), findsOneWidget);
    expect(find.text('STEM Scholarship'), findsNothing);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    expect(find.text('STEM Scholarship'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Scholarship'));
    await tester.pumpAndSettle();
    expect(find.text('STEM Scholarship'), findsOneWidget);
    expect(find.text('Career Mentorship'), findsNothing);
  });

  test('Profile, dream and roadmap persist across a controller restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageService(prefs);

    final first = AppController(
      LocalDreamRepository(storage),
      roadmapRepository: LocalRoadmapRepository(storage),
      learningRepository: LocalLearningRepository(storage),
    );
    await first.load();
    await first.updateProfile(
      firstName: 'Amani',
      age: 18,
      country: 'Rwanda',
      educationLevel: EducationLevel.highSchool,
    );
    await first.createDream(
      title: 'Become a doctor',
      category: DreamCategory.medicineHealth,
      currentStage: CurrentStage.exploring,
      challenges: const [DreamChallenge.needEducation],
    );
    await first.completeOnboarding();
    await first.buildRoadmap();
    // Complete the first step so state persists.
    final firstStep = first.currentStep;
    await first.toggleStep(firstStep!);

    // Simulate a fresh app launch using the same backing storage.
    final second = AppController(
      LocalDreamRepository(storage),
      roadmapRepository: LocalRoadmapRepository(storage),
      learningRepository: LocalLearningRepository(storage),
    );
    await second.load();

    expect(second.isOnboarded, isTrue);
    expect(second.firstName, 'Amani');
    expect(second.profile?.age, 18);
    expect(second.dream?.title, 'Become a doctor');
    expect(second.dream?.category, DreamCategory.medicineHealth);
    expect(second.dream?.currentStage, CurrentStage.exploring);
    expect(second.dream?.challenges, [DreamChallenge.needEducation]);
    expect(second.roadmap, isNotNull);
    expect(second.totalSteps, first.totalSteps);
    expect(second.completedSteps, 1);
    expect(second.currentStep, isNotNull);
  });
}
