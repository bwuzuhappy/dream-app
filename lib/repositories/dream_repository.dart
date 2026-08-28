import '../models/dream.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the source of dream entries.
///
/// UI should communicate with this interface rather than the storage
/// implementation directly, so it can later be swapped for a remote
/// (e.g. Supabase) implementation without touching screens.
abstract class DreamRepository {
  /// Returns all recorded dreams, newest first.
  Future<List<Dream>> getDreams();

  /// Returns a single dream by [id], or null if not found.
  Future<Dream?> getDreamById(String id);

  /// Creates and persists a new dream. Returns the created dream.
  Future<Dream> addDream({
    required String title,
    required String description,
    required DreamMood mood,
    List<String> tags,
  });

  /// Persists changes to an existing dream.
  Future<Dream> updateDream(Dream dream);

  /// Removes a dream by [id].
  Future<void> deleteDream(String id);

  /// Returns dreams whose title, description or tags match [query].
  Future<List<Dream>> searchDreams(String query);
}

/// Local journal backed by [LocalStorageService].
class LocalDreamRepository implements DreamRepository {
  LocalDreamRepository(this._storage);

  final LocalStorageService _storage;

  List<Dream>? _cache;
  bool _loaded = false;

  Future<List<Dream>> _ensureLoaded() async {
    if (!_loaded) {
      _cache = await _storage.loadDreams();
      _loaded = true;
    }
    return _cache!;
  }

  @override
  Future<List<Dream>> getDreams() async {
    return List.unmodifiable(await _ensureLoaded());
  }

  @override
  Future<Dream?> getDreamById(String id) async {
    final dreams = await _ensureLoaded();
    for (final dream in dreams) {
      if (dream.id == id) return dream;
    }
    return null;
  }

  @override
  Future<Dream> addDream({
    required String title,
    required String description,
    required DreamMood mood,
    List<String> tags = const [],
  }) async {
    final now = DateTime.now();
    final dream = Dream(
      id: 'dream-${now.microsecondsSinceEpoch}-${_randomSuffix()}',
      title: title.trim(),
      description: description.trim(),
      mood: mood,
      tags: List.unmodifiable(tags),
      createdAt: now,
      updatedAt: now,
    );

    final dreams = await _ensureLoaded();
    dreams.insert(0, dream);
    await _storage.saveDreams(dreams);
    return dream;
  }

  String _randomSuffix() {
    return DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  }

  @override
  Future<Dream> updateDream(Dream dream) async {
    final dreams = await _ensureLoaded();
    final updated = dream.copyWith(updatedAt: DateTime.now());

    final index = dreams.indexWhere((d) => d.id == updated.id);
    if (index == -1) {
      throw StateError('Dream not found: ${updated.id}');
    }
    dreams[index] = updated;
    dreams.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _storage.saveDreams(dreams);
    return updated;
  }

  @override
  Future<void> deleteDream(String id) async {
    final dreams = await _ensureLoaded();
    dreams.removeWhere((d) => d.id == id);
    await _storage.saveDreams(dreams);
  }

  @override
  Future<List<Dream>> searchDreams(String query) async {
    final dreams = await _ensureLoaded();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(dreams);

    return dreams
        .where(
          (d) =>
              d.title.toLowerCase().contains(q) ||
              d.description.toLowerCase().contains(q) ||
              d.tags.any((t) => t.toLowerCase().contains(q)),
        )
        .toList();
  }
}
