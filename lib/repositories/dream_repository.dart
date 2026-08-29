import '../models/dream.dart';
import '../models/goal.dart';
import '../models/user_profile.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the source of the user's profile, dream and goals.
///
/// The UI communicates with this interface rather than storage directly, so it
/// can later be swapped for a remote (e.g. Supabase) implementation without
/// touching screens.
abstract class DreamRepository {
  // Profile
  Future<UserProfile?> getProfile();
  Future<UserProfile> saveProfile(UserProfile profile);

  // Dream
  Future<Dream?> getMyDream();
  Future<Dream> saveDream(Dream dream);

  // Goals
  Future<List<Goal>> getGoals(String dreamId);
  Future<List<Goal>> saveGoals(List<Goal> goals);
}

/// Local implementation backed by [LocalStorageService].
class LocalDreamRepository implements DreamRepository {
  LocalDreamRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<UserProfile?> getProfile() => _storage.loadProfile();

  @override
  Future<UserProfile> saveProfile(UserProfile profile) async {
    await _storage.saveProfile(profile);
    return profile;
  }

  @override
  Future<Dream?> getMyDream() => _storage.loadDream();

  @override
  Future<Dream> saveDream(Dream dream) async {
    await _storage.saveDream(dream);
    return dream;
  }

  @override
  Future<List<Goal>> getGoals(String dreamId) async {
    final goals = await _storage.loadGoals();
    return goals.where((g) => g.dreamId == dreamId).toList();
  }

  @override
  Future<List<Goal>> saveGoals(List<Goal> goals) async {
    await _storage.saveGoals(goals);
    return goals;
  }
}
