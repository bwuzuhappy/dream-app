import '../models/goal.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the source of the user's goals/milestones.
///
/// Kept separate from the roadmap repository so goals can evolve independently
/// and later be served from a remote source without touching screens.
abstract class GoalRepository {
  Future<List<Goal>> getGoals(String dreamId);
  Future<List<Goal>> saveGoals(List<Goal> goals);
}

/// Local implementation backed by [LocalStorageService].
class LocalGoalRepository implements GoalRepository {
  LocalGoalRepository(this._storage);

  final LocalStorageService _storage;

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
