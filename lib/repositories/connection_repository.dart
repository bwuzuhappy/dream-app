import '../models/connection.dart';
import '../services/local_storage_service.dart';

/// Abstraction over persistence of the user's connections (mentors, communities).
abstract class ConnectionRepository {
  Future<List<Connection>> loadConnections();
  Future<List<Connection>> saveConnections(List<Connection> connections);
}

/// Local, storage-backed [ConnectionRepository].
class LocalConnectionRepository implements ConnectionRepository {
  LocalConnectionRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<Connection>> loadConnections() => _storage.loadConnections();

  @override
  Future<List<Connection>> saveConnections(List<Connection> connections) async {
    await _storage.saveConnections(connections);
    return connections;
  }
}
