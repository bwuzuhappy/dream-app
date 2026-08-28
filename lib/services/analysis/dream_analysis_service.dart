import '../../models/dream.dart';
import '../../models/dream_analysis.dart';
import '../../repositories/analysis_repository.dart';
import '../ai/ai_service.dart';

/// Orchestrates dream analysis by combining a provider-agnostic [AiService]
/// with an [AnalysisRepository] for persistence.
///
/// The UI depends on this service (via the controller). Swapping the AI
/// provider only requires exchanging the [AiService] implementation — screens
/// and persistence are unchanged.
class DreamAnalysisService {
  DreamAnalysisService(this._aiService, this._repository);

  final AiService _aiService;
  final AnalysisRepository _repository;

  /// The active AI provider name (for labeling/diagnostics).
  String get providerName => _aiService.providerName;

  Future<DreamAnalysis?> analysisForDream(String dreamId) {
    return _repository.getAnalysisForDream(dreamId);
  }

  Future<List<DreamAnalysis>> allAnalyses() {
    return _repository.getAnalyses();
  }

  /// Generates an analysis via the AI provider for [dream] WITHOUT persisting.
  ///
  /// The original dream is never modified. Use [save] to persist the result.
  Future<DreamAnalysis> generate(Dream dream) {
    return _aiService.analyzeDream(dream);
  }

  /// Persists a generated [analysis], associating it with its dream.
  Future<DreamAnalysis> save(DreamAnalysis analysis) {
    return _repository.saveAnalysis(analysis);
  }

  /// Removes the saved analysis for [dreamId], if present.
  Future<void> deleteAnalysis(String dreamId) {
    return _repository.deleteAnalysis(dreamId);
  }
}
