import 'package:flutter/foundation.dart';

import '../../../models/dream.dart';
import '../../../repositories/dream_repository.dart';

/// Shared observable state for the dream journal.
///
/// Screens watch this controller (via [DreamScope]) so the UI updates
/// immediately after dreams are added, edited or deleted — no app restart
/// required.
class DreamController extends ChangeNotifier {
  DreamController(this._repository);

  final DreamRepository _repository;

  List<Dream> _dreams = [];
  bool _loading = true;
  Object? _error;

  List<Dream> get dreams => _dreams;
  bool get loading => _loading;
  bool get hasLoaded => !_loading;
  Object? get error => _error;

  Dream? getDreamById(String id) {
    for (final dream in _dreams) {
      if (dream.id == id) return dream;
    }
    return null;
  }

  /// Loads the journal from the repository.
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _dreams = await _repository.getDreams();
    } catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Dream> addDream({
    required String title,
    required String description,
    required DreamMood mood,
    List<String> tags = const [],
  }) async {
    final dream = await _repository.addDream(
      title: title,
      description: description,
      mood: mood,
      tags: tags,
    );
    await _reload();
    return dream;
  }

  Future<Dream> updateDream(Dream dream) async {
    final updated = await _repository.updateDream(dream);
    await _reload();
    return updated;
  }

  Future<void> deleteDream(String id) async {
    await _repository.deleteDream(id);
    await _reload();
  }

  Future<void> _reload() async {
    _dreams = await _repository.getDreams();
    notifyListeners();
  }

  // ---- Statistics (used by Insights / Profile) ----

  int get totalDreams => _dreams.length;

  int get dreamsThisWeek {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = today.subtract(const Duration(days: 6));

    return _dreams.where((d) {
      final day = DateTime(
        d.createdAt.year,
        d.createdAt.month,
        d.createdAt.day,
      );
      return !day.isBefore(weekAgo) && !day.isAfter(today);
    }).length;
  }

  DreamMood? get mostCommonMood {
    if (_dreams.isEmpty) return null;
    final counts = <DreamMood, int>{};
    for (final dream in _dreams) {
      counts[dream.mood] = (counts[dream.mood] ?? 0) + 1;
    }
    DreamMood? best;
    var bestCount = -1;
    counts.forEach((mood, count) {
      if (count > bestCount) {
        best = mood;
        bestCount = count;
      }
    });
    return best;
  }

  /// Number of consecutive days with at least one recorded dream, ending today
  /// or yesterday.
  int get currentStreak {
    if (_dreams.isEmpty) return 0;

    final days = _dreams
        .map(
          (d) => DateTime(d.createdAt.year, d.createdAt.month, d.createdAt.day),
        )
        .toSet();

    var streak = 0;
    final today = DateTime.now();
    var cursor = DateTime(today.year, today.month, today.day);
    if (!days.contains(cursor)) {
      // Allow the streak to persist if the last dream was yesterday.
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
