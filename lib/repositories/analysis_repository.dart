import '../models/dream_analysis.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the source of dream analyses.
///
/// UI communicates with this interface (never with storage directly) so it can
/// later be swapped for a remote (e.g. Supabase) implementation.
abstract class AnalysisRepository {
  /// Returns the saved analysis for [dreamId], or null if none exists.
  Future<DreamAnalysis?> getAnalysisForDream(String dreamId);

  /// Returns all saved analyses, newest first.
  Future<List<DreamAnalysis>> getAnalyses();

  /// Persists [analysis], replacing any existing analysis for the same dream.
  /// Returns the saved analysis.
  Future<DreamAnalysis> saveAnalysis(DreamAnalysis analysis);

  /// Removes the analysis associated with [dreamId], if any.
  Future<void> deleteAnalysis(String dreamId);
}

/// Local analysis store backed by [LocalStorageService].
class LocalAnalysisRepository implements AnalysisRepository {
  LocalAnalysisRepository(this._storage);

  final LocalStorageService _storage;

  List<DreamAnalysis>? _cache;
  bool _loaded = false;

  Future<List<DreamAnalysis>> _ensureLoaded() async {
    if (!_loaded) {
      _cache = await _storage.loadAnalyses();
      _loaded = true;
    }
    return _cache!;
  }

  @override
  Future<DreamAnalysis?> getAnalysisForDream(String dreamId) async {
    final analyses = await _ensureLoaded();
    for (final analysis in analyses) {
      if (analysis.dreamId == dreamId) return analysis;
    }
    return null;
  }

  @override
  Future<List<DreamAnalysis>> getAnalyses() async {
    return List.unmodifiable(await _ensureLoaded());
  }

  @override
  Future<DreamAnalysis> saveAnalysis(DreamAnalysis analysis) async {
    final analyses = await _ensureLoaded();
    final index = analyses.indexWhere((a) => a.dreamId == analysis.dreamId);
    if (index >= 0) {
      analyses[index] = analysis;
    } else {
      analyses.add(analysis);
    }
    analyses.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _storage.saveAnalyses(analyses);
    return analysis;
  }

  @override
  Future<void> deleteAnalysis(String dreamId) async {
    final analyses = await _ensureLoaded();
    analyses.removeWhere((a) => a.dreamId == dreamId);
    await _storage.saveAnalyses(analyses);
  }
}
