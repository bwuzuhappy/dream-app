import '../models/skill_progress.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the persistence of the user's skill progress.
///
/// Tracks the user's self-managed journey (status + progress) for skills. The
/// skill *definitions* come from the engine; this repository persists only the
/// user's progress against those skills.
abstract class SkillProgressRepository {
  Future<List<SkillProgress>> loadAll();
  Future<void> saveAll(List<SkillProgress> progress);
}

/// Local, storage-backed [SkillProgressRepository].
class LocalSkillProgressRepository implements SkillProgressRepository {
  LocalSkillProgressRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<SkillProgress>> loadAll() => _storage.loadSkillProgress();

  @override
  Future<void> saveAll(List<SkillProgress> progress) =>
      _storage.saveSkillProgress(progress);
}
