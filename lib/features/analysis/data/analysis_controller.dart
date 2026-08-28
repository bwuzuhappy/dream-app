import 'package:flutter/foundation.dart';

import '../../../models/dream.dart';
import '../../../models/dream_analysis.dart';
import '../../../services/analysis/dream_analysis_service.dart';

/// Shared observable state for dream analyses.
///
/// Screens watch this controller (via [DreamScope]) so the UI knows
/// immediately when an analysis has been generated or saved.
class AnalysisController extends ChangeNotifier {
  AnalysisController({required DreamAnalysisService analysisService})
    : _service = analysisService;

  final DreamAnalysisService _service;

  final Map<String, DreamAnalysis> _byDreamId = {};
  bool _loading = true;

  List<DreamAnalysis> get analyses => _byDreamId.values.toList();

  bool get loading => _loading;
  bool get hasLoaded => !_loading;

  bool hasAnalysis(String dreamId) => _byDreamId.containsKey(dreamId);

  DreamAnalysis? analysisForDream(String dreamId) => _byDreamId[dreamId];

  int get analyzedCount => _byDreamId.length;

  /// Loads all saved analyses.
  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _byDreamId.clear();
    final analyses = await _service.allAnalyses();
    for (final analysis in analyses) {
      _byDreamId[analysis.dreamId] = analysis;
    }
    _loading = false;
    notifyListeners();
  }

  /// Runs the AI provider for [dream] (not persisted). The dream is untouched.
  Future<DreamAnalysis> generate(Dream dream) {
    return _service.generate(dream);
  }

  /// Persists an analysis and updates shared state.
  Future<void> save(DreamAnalysis analysis) async {
    await _service.save(analysis);
    _byDreamId[analysis.dreamId] = analysis;
    notifyListeners();
  }

  /// Removes a saved analysis for [dreamId], if present.
  Future<void> delete(String dreamId) async {
    await _service.deleteAnalysis(dreamId);
    _byDreamId.remove(dreamId);
    notifyListeners();
  }

  /// Convenience: run the AI and persist in one step (used by programmatic
  /// flows such as tests or future batch integrations).
  Future<DreamAnalysis> analyzeAndSave(Dream dream) async {
    final generated = await _service.generate(dream);
    await save(generated);
    return generated;
  }

  // ---- Statistics / data hooks (power future insights; no fabrication) ----

  /// Symbols that appear across multiple saved analyses, with their frequency.
  ///
  /// Returns a maintenance-safe map so empty data yields an empty result
  /// rather than invented statistics.
  Map<String, int> get recurringSymbols {
    final counts = <String, int>{};
    for (final analysis in _byDreamId.values) {
      for (final symbol in analysis.symbols) {
        final name = symbol.name;
        counts[name] = (counts[name] ?? 0) + 1;
      }
    }
    // Only symbols that recur in more than one dream are "recurring".
    return Map.fromEntries(counts.entries.where((e) => e.value > 1));
  }

  /// Themes that appear across multiple saved analyses.
  Map<String, int> get recurringThemes {
    final counts = <String, int>{};
    for (final analysis in _byDreamId.values) {
      for (final theme in analysis.themes) {
        counts[theme] = (counts[theme] ?? 0) + 1;
      }
    }
    return Map.fromEntries(counts.entries.where((e) => e.value > 1));
  }

  /// Emotions that appear across multiple saved analyses.
  Map<String, int> get recurringEmotions {
    final counts = <String, int>{};
    for (final analysis in _byDreamId.values) {
      for (final emotion in analysis.emotions) {
        counts[emotion.name] = (counts[emotion.name] ?? 0) + 1;
      }
    }
    return Map.fromEntries(counts.entries.where((e) => e.value > 1));
  }
}
