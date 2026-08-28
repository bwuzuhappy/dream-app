import 'package:flutter/widgets.dart';

import '../../features/analysis/data/analysis_controller.dart';
import '../../features/dreams/data/dream_controller.dart';

/// A composite notifier that forwards signals from both the dream journal and
/// the analysis state, so widgets depending on [DreamScope] rebuild when
/// either controller changes.
class _AppScopeNotifier extends ChangeNotifier {
  _AppScopeNotifier(this.dream, this.analysis) {
    dream.addListener(_forward);
    analysis.addListener(_forward);
  }

  final DreamController dream;
  final AnalysisController analysis;

  void _forward() => notifyListeners();

  @override
  void dispose() {
    dream.removeListener(_forward);
    analysis.removeListener(_forward);
    super.dispose();
  }
}

/// Provides shared [DreamController] and [AnalysisController] instances to the
/// widget tree and rebuilds dependents whenever journal or analysis state
/// changes.
class DreamScope extends InheritedNotifier<_AppScopeNotifier> {
  DreamScope({
    super.key,
    required DreamController dreamController,
    required AnalysisController analysisController,
    required super.child,
  }) : super(notifier: _AppScopeNotifier(dreamController, analysisController));

  static _AppScopeNotifier? _notifierOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DreamScope>()?.notifier;
  }

  static DreamController? maybeDreamOf(BuildContext context) {
    return _notifierOf(context)?.dream;
  }

  static DreamController of(BuildContext context) {
    final controller = maybeDreamOf(context);
    assert(controller != null, 'No DreamScope found in context.');
    return controller!;
  }

  static AnalysisController? maybeAnalysisOf(BuildContext context) {
    return _notifierOf(context)?.analysis;
  }

  static AnalysisController analysisOf(BuildContext context) {
    final controller = maybeAnalysisOf(context);
    assert(controller != null, 'No DreamScope found in context.');
    return controller!;
  }
}
