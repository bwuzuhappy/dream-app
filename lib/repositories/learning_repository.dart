import '../models/learning_path.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the source of the user's [LearningPath].
///
/// The UI communicates with this interface rather than storage directly, so it
/// can later be swapped for a remote implementation without touching screens.
abstract class LearningRepository {
  Future<LearningPath?> getMyLearningPath();
  Future<LearningPath> saveLearningPath(LearningPath path);
  Future<void> clearLearningPath();
}

/// Local implementation backed by [LocalStorageService].
class LocalLearningRepository implements LearningRepository {
  LocalLearningRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<LearningPath?> getMyLearningPath() => _storage.loadLearningPath();

  @override
  Future<LearningPath> saveLearningPath(LearningPath path) async {
    await _storage.saveLearningPath(path);
    return path;
  }

  @override
  Future<void> clearLearningPath() => _storage.clearLearningPath();
}
