import '../../models/dream.dart';
import '../../models/user_profile.dart';
import 'dream_engine.dart';

/// A [DreamEngine] implementation that will eventually talk to a secure
/// backend hosting an AI Dream Engine.
///
/// For now this is a placeholder: constructing it signals the intent, while the
/// actual generation is still performed by [LocalDreamEngine]. AI API keys must
/// NEVER live in the mobile application.
class DreamEngineService implements DreamEngine {
  DreamEngineService({required this._next});

  final DreamEngine _next;

  @override
  Future<DreamPlan> generateRoadmap(Dream dream, UserProfile? profile) {
    return _next.generateRoadmap(dream, profile);
  }
}
