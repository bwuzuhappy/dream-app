import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/dream.dart';
import '../models/dream_analysis.dart';

/// Handles local persistence of the dream journal.
///
/// UI screens must not call this directly; they should talk to a
/// [DreamRepository] / [AnalysisRepository] instead. This keeps storage
/// swappable.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _dreamsKey = 'dreams_v1';
  static const String _analysesKey = 'dream_analyses_v1';

  /// Loads all persisted dreams, newest first.
  Future<List<Dream>> loadDreams() async {
    final raw = _prefs.getString(_dreamsKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final dreams = decoded
          .map((e) => Dream.fromJson(e as Map<String, dynamic>))
          .toList();
      dreams.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return dreams;
    } catch (_) {
      // Corrupt or incompatible data; return empty rather than crash.
      return [];
    }
  }

  /// Persists the full list of dreams.
  Future<void> saveDreams(List<Dream> dreams) async {
    final encoded = jsonEncode(dreams.map((d) => d.toJson()).toList());
    await _prefs.setString(_dreamsKey, encoded);
  }

  /// Loads all persisted dream analyses.
  Future<List<DreamAnalysis>> loadAnalyses() async {
    final raw = _prefs.getString(_analysesKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final analyses = decoded
          .map((e) => DreamAnalysis.fromJson(e as Map<String, dynamic>))
          .toList();
      analyses.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return analyses;
    } catch (_) {
      // Corrupt or incompatible data; return empty rather than crash.
      return [];
    }
  }

  /// Persists the full list of dream analyses.
  Future<void> saveAnalyses(List<DreamAnalysis> analyses) async {
    final encoded = jsonEncode(analyses.map((a) => a.toJson()).toList());
    await _prefs.setString(_analysesKey, encoded);
  }
}
