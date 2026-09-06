import '../models/community.dart';
import '../services/local_storage_service.dart';

/// Abstraction over persistence of the user's community memberships.
abstract class CommunityRepository {
  Future<List<CommunityMembership>> loadMemberships();
  Future<List<CommunityMembership>> saveMemberships(
    List<CommunityMembership> memberships,
  );
}

/// Local, storage-backed [CommunityRepository].
class LocalCommunityRepository implements CommunityRepository {
  LocalCommunityRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<CommunityMembership>> loadMemberships() =>
      _storage.loadCommunityMemberships();

  @override
  Future<List<CommunityMembership>> saveMemberships(
    List<CommunityMembership> memberships,
  ) async {
    await _storage.saveCommunityMemberships(memberships);
    return memberships;
  }
}
