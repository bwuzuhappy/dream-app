import 'ai_service.dart';

/// Describes an AI provider that can be instantiated without exposing any
/// secrets to the client.
///
/// The future production architecture is:
///
///     Flutter  →  Backend API  →  AI Provider
///
/// API keys and credentials must live on the backend, never in Flutter source
/// code or committed environment files. This abstraction is what lets the
/// provider change without rewriting any UI.
class AiProvider {
  AiProvider({required this.name, required this.serviceBuilder});

  /// Human-readable provider name, e.g. "Mock", "Backend (OpenAI)".
  final String name;

  /// Builds the concrete [AiService] for this provider.
  final AiService Function() serviceBuilder;

  AiService build() => serviceBuilder();
}
