import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dream_app/app.dart';
import 'package:dream_app/core/widgets/app_button.dart';
import 'package:dream_app/features/analysis/data/analysis_controller.dart';
import 'package:dream_app/features/dreams/data/dream_controller.dart';
import 'package:dream_app/models/dream.dart';
import 'package:dream_app/repositories/analysis_repository.dart';
import 'package:dream_app/repositories/dream_repository.dart';
import 'package:dream_app/services/ai/mock_ai_service.dart';
import 'package:dream_app/services/analysis/dream_analysis_service.dart';
import 'package:dream_app/services/local_storage_service.dart';

class _TestDeps {
  _TestDeps({required this.dreamController, required this.analysisController});

  final DreamController dreamController;
  final AnalysisController analysisController;
}

Future<_TestDeps> _testDeps() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);

  final dreamController = DreamController(LocalDreamRepository(storage));
  await dreamController.load();

  final analysisController = AnalysisController(
    analysisService: DreamAnalysisService(
      const MockAiService(),
      LocalAnalysisRepository(storage),
    ),
  );
  await analysisController.load();

  return _TestDeps(
    dreamController: dreamController,
    analysisController: analysisController,
  );
}

Future<Dream> _seedDream(DreamController controller, String title) async {
  return controller.addDream(
    title: title,
    description: 'A short description for $title.',
    mood: DreamMood.calm,
    tags: const ['test'],
  );
}

Future<void> _pumpApp(WidgetTester tester, _TestDeps deps) async {
  await tester.pumpWidget(
    DreamApp(
      dreamController: deps.dreamController,
      analysisController: deps.analysisController,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('App renders home screen with navigation bar', (
    WidgetTester tester,
  ) async {
    final deps = await _testDeps();
    await _pumpApp(tester, deps);

    expect(find.text('Capture a dream'), findsOneWidget);
    expect(find.text('Recent Dreams'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Dreams'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches between destinations', (
    WidgetTester tester,
  ) async {
    final deps = await _testDeps();
    await _pumpApp(tester, deps);

    await tester.tap(find.text('Dreams'));
    await tester.pumpAndSettle();
    expect(find.text('My Dreams'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Your Dream Insights'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your Dream Journey'), findsOneWidget);
  });

  testWidgets('Recording a dream adds it to the journal', (
    WidgetTester tester,
  ) async {
    final deps = await _testDeps();
    await _pumpApp(tester, deps);

    await tester.tap(find.text('Dreams'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Record a Dream'));
    await tester.pumpAndSettle();

    expect(find.text('Record a Dream'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter a title...'),
      'Flying Test',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tell your dream...'),
      'I was flying over the ocean.',
    );
    await tester.tap(find.text('Save Dream'));
    await tester.pumpAndSettle();

    expect(find.text('My Dreams'), findsOneWidget);
    expect(find.text('Flying Test'), findsOneWidget);
    expect(deps.dreamController.totalDreams, 1);
  });

  testWidgets('Editing a dream updates it', (WidgetTester tester) async {
    final deps = await _testDeps();
    await _seedDream(deps.dreamController, 'Original Title');
    await _pumpApp(tester, deps);

    await tester.tap(find.text('Dreams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Original Title'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    // Change the title (first form field).
    await tester.enterText(find.byType(TextFormField).first, 'Edited Title');
    await tester.tap(find.text('Save Dream'));
    await tester.pumpAndSettle();

    // Back on the detail screen with the updated title.
    expect(find.text('Edited Title'), findsOneWidget);
    expect(deps.dreamController.dreams.first.title, 'Edited Title');
  });

  testWidgets('Deleting a dream removes it after confirmation', (
    WidgetTester tester,
  ) async {
    final deps = await _testDeps();
    await _seedDream(deps.dreamController, 'Doomed Dream');
    await _pumpApp(tester, deps);

    await tester.tap(find.text('Dreams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doomed Dream'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Confirmation dialog.
    expect(find.text('Delete this dream?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    // Back on the empty Dreams screen.
    expect(find.text('My Dreams'), findsOneWidget);
    expect(find.text('Doomed Dream'), findsNothing);
    expect(deps.dreamController.totalDreams, 0);
  });

  testWidgets('Search filters dreams while typing', (
    WidgetTester tester,
  ) async {
    final deps = await _testDeps();
    await _seedDream(deps.dreamController, 'Alpha Dream');
    await _seedDream(deps.dreamController, 'Beta Dream');
    await _pumpApp(tester, deps);

    await tester.tap(find.text('Dreams'));
    await tester.pumpAndSettle();

    expect(find.text('Alpha Dream'), findsOneWidget);
    expect(find.text('Beta Dream'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Alpha');
    await tester.pumpAndSettle();

    expect(find.text('Alpha Dream'), findsOneWidget);
    expect(find.text('Beta Dream'), findsNothing);
  });

  test('Dreams persist across a controller restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageService(prefs);

    final first = DreamController(LocalDreamRepository(storage));
    await first.load();
    await first.addDream(
      title: 'Persisted',
      description: 'Still here',
      mood: DreamMood.happy,
    );

    // Simulate a fresh app launch using the same backing storage.
    final second = DreamController(LocalDreamRepository(storage));
    await second.load();
    expect(second.totalDreams, 1);
    expect(second.dreams.first.title, 'Persisted');
  });

  testWidgets('Analyzing a dream produces a saveable analysis', (
    WidgetTester tester,
  ) async {
    final deps = await _testDeps();
    final dream = await _seedDream(deps.dreamController, 'Flying Dream');
    await _pumpApp(tester, deps);

    // Open the dream detail screen.
    await tester.tap(find.text('Dreams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flying Dream'));
    await tester.pumpAndSettle();

    // Analyze button should be present (no analysis yet).
    expect(find.widgetWithText(AppButton, 'Analyze Dream'), findsOneWidget);

    // Scroll the button into view (it sits below the fold on small screens).
    final analyzeButton = find.widgetWithText(AppButton, 'Analyze Dream');
    await tester.ensureVisible(analyzeButton);
    await tester.pumpAndSettle();

    await tester.tap(analyzeButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300)); // fade transition

    // Loading experience appears.
    expect(find.text('Dreaming up insights...'), findsOneWidget);

    // Advance through the simulated latency, then settle.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Result screen with interpretation sections.
    expect(find.text('Overall Interpretation'), findsOneWidget);

    // Scroll to the Save button at the bottom of the lazy result list.
    await tester.scrollUntilVisible(
      find.text('Save Analysis'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Save Analysis'), findsOneWidget);

    // Save it.
    await tester.tap(find.text('Save Analysis'));
    await tester.pumpAndSettle();

    expect(deps.analysisController.hasAnalysis(dream.id), isTrue);

    // Reopen the dream — now shows "View Analysis".
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('View Analysis'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('View Analysis'), findsOneWidget);
    expect(deps.analysisController.analyzedCount, 1);
  });
}
