import '../models/roadmap.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the source of the user's generated [Roadmap].
///
/// The UI communicates with this interface rather than storage directly, so it
/// can later be swapped for a remote implementation without touching screens.
abstract class RoadmapRepository {
  Future<Roadmap?> getMyRoadmap();
  Future<Roadmap> saveRoadmap(Roadmap roadmap);
  Future<void> clearRoadmap();
}

/// Local implementation backed by [LocalStorageService].
class LocalRoadmapRepository implements RoadmapRepository {
  LocalRoadmapRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<Roadmap?> getMyRoadmap() => _storage.loadRoadmap();

  @override
  Future<Roadmap> saveRoadmap(Roadmap roadmap) async {
    await _storage.saveRoadmap(roadmap);
    return roadmap;
  }

  @override
  Future<void> clearRoadmap() => _storage.clearRoadmap();
}
