import '../models/achievement.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the persistence of the user's achievements.
abstract class AchievementRepository {
  Future<List<Achievement>> loadAll();
  Future<List<Achievement>> saveAll(List<Achievement> achievements);
}

/// Local, storage-backed [AchievementRepository].
class LocalAchievementRepository implements AchievementRepository {
  LocalAchievementRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<Achievement>> loadAll() => _storage.loadAchievements();

  @override
  Future<List<Achievement>> saveAll(List<Achievement> achievements) async {
    await _storage.saveAchievements(achievements);
    return achievements;
  }
}
