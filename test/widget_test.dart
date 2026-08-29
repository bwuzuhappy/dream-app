import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dream_app/app.dart';
import 'package:dream_app/core/constants/app_strings.dart';
import 'package:dream_app/core/state/app_controller.dart';
import 'package:dream_app/core/widgets/goal_card.dart';
import 'package:dream_app/models/enums.dart';
import 'package:dream_app/repositories/dream_repository.dart';
import 'package:dream_app/services/local_storage_service.dart';

/// Builds a clean AppController backed by throwaway in-memory storage.
Future<AppController> _newController() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final controller = AppController(LocalDreamRepository(storage));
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

/// Drives the 4-screen onboarding flow: Welcome → Profile → Dream → Complete.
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

  // Dream setup → Complete → Main app.
  expect(find.text(AppStrings.completeTitle), findsOneWidget);
  await tester.tap(find.text(AppStrings.buildMyPath));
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

  testWidgets('Roadmap is seeded and progress derives from milestones', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);
    await _completeOnboarding(tester);

    expect(controller.totalMilestones, 8);
    expect(controller.progressPercent, 12.5);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 8 milestones completed'), findsOneWidget);

    // Toggle the first upcoming milestone.
    await tester.tap(
      find.widgetWithText(GoalCard, 'Build the right skills'),
    );
    await tester.pumpAndSettle();
    expect(controller.progressPercent, 25);
    expect(controller.completedMilestones, 2);
  });

  testWidgets('My Dream tab shows the ambition and its roadmap', (
    WidgetTester tester,
  ) async {
    final controller = await _newController();
    await _pumpApp(tester, controller);
    await _completeOnboarding(tester);

    await tester.tap(find.text('My Dream'));
    await tester.pumpAndSettle();

    expect(find.text('Become a software engineer'), findsOneWidget);
    expect(find.text('Understand your goal'), findsOneWidget);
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

  test('Profile, dream and goals persist across a controller restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageService(prefs);

    final first = AppController(LocalDreamRepository(storage));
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

    // Simulate a fresh app launch using the same backing storage.
    final second = AppController(LocalDreamRepository(storage));
    await second.load();

    expect(second.isOnboarded, isTrue);
    expect(second.firstName, 'Amani');
    expect(second.profile?.age, 18);
    expect(second.dream?.title, 'Become a doctor');
    expect(second.dream?.category, DreamCategory.medicineHealth);
    expect(second.dream?.currentStage, CurrentStage.exploring);
    expect(second.dream?.challenges, [DreamChallenge.needEducation]);
    expect(second.totalMilestones, 8);
    expect(second.completedMilestones, 1);
  });
}