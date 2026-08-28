import '../../models/dream.dart';
import '../../models/dream_analysis.dart';

/// Failure produced when an AI service cannot generate an analysis.
class AiAnalysisException implements Exception {
  AiAnalysisException(this.message);

  final String message;

  @override
  String toString() => 'AiAnalysisException: $message';
}

/// Abstraction over any dream-analysis AI provider.
///
/// The UI must depend only on this interface, never on a concrete provider.
/// Implementations include the local development [MockAiService] and a future
/// backend-backed service.
abstract class AiService {
  /// The provider name, used for labeling/diagnostics.
  String get providerName;

  /// Generates a structured [DreamAnalysis] for the given [dream].
  ///
  /// Always asynchronous so the UI is never blocked. Implementations should
  /// return content framed as reflective possibilities and must never present
  /// output as a diagnosis, prediction or factual claim.
  Future<DreamAnalysis> analyzeDream(Dream dream);
}
