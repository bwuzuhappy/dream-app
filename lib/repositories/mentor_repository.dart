import '../models/mentorship_request.dart';
import '../services/local_storage_service.dart';
import '../services/mentorship/mentor_safety_service.dart';

/// Abstraction over persistence of the user's mentorship state: saved mentors,
/// blocked mentors, mentorship requests and mentor reports.
abstract class MentorRepository {
  Future<List<String>> loadSavedMentorIds();
  Future<void> saveSavedMentorIds(List<String> ids);

  Future<List<String>> loadBlockedMentorIds();
  Future<void> saveBlockedMentorIds(List<String> ids);

  Future<List<MentorshipRequest>> loadRequests();
  Future<List<MentorshipRequest>> saveRequests(List<MentorshipRequest> requests);

  Future<List<MentorReport>> loadReports();
  Future<List<MentorReport>> saveReports(List<MentorReport> reports);
}

/// Local, storage-backed [MentorRepository].
class LocalMentorRepository implements MentorRepository {
  LocalMentorRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<String>> loadSavedMentorIds() => _storage.loadSavedMentorIds();

  @override
  Future<void> saveSavedMentorIds(List<String> ids) =>
      _storage.saveSavedMentorIds(ids);

  @override
  Future<List<String>> loadBlockedMentorIds() => _storage.loadBlockedMentorIds();

  @override
  Future<void> saveBlockedMentorIds(List<String> ids) =>
      _storage.saveBlockedMentorIds(ids);

  @override
  Future<List<MentorshipRequest>> loadRequests() =>
      _storage.loadMentorshipRequests();

  @override
  Future<List<MentorshipRequest>> saveRequests(
    List<MentorshipRequest> requests,
  ) async {
    await _storage.saveMentorshipRequests(requests);
    return requests;
  }

  @override
  Future<List<MentorReport>> loadReports() => _storage.loadMentorReports();

  @override
  Future<List<MentorReport>> saveReports(List<MentorReport> reports) async {
    await _storage.saveMentorReports(reports);
    return reports;
  }
}
