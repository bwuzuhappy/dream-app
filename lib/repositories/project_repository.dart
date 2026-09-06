import '../models/project.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the source of the user's projects / portfolio pieces.
abstract class ProjectRepository {
  Future<List<Project>> loadProjects();
  Future<List<Project>> saveProjects(List<Project> projects);
}

/// Local, storage-backed [ProjectRepository].
class LocalProjectRepository implements ProjectRepository {
  LocalProjectRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<Project>> loadProjects() => _storage.loadProjects();

  @override
  Future<List<Project>> saveProjects(List<Project> projects) async {
    await _storage.saveProjects(projects);
    return projects;
  }
}
