import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/dream.dart';
import '../models/goal.dart';
import '../models/roadmap.dart';
import '../models/user_profile.dart';

/// Handles local persistence of profile, dream and goal data.
///
/// UI screens must not call this directly; they should talk to a repository.
/// This keeps storage swappable (e.g. for a future backend).
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _profileKey = 'profile_v1';
  static const String _dreamKey = 'dream_v1';
  static const String _goalsKey = 'goals_v1';
  static const String _roadmapKey = 'roadmap_v1';

  // ---- Profile ----

  Future<UserProfile?> loadProfile() async {
    final raw = _prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  // ---- Dream ----

  Future<Dream?> loadDream() async {
    final raw = _prefs.getString(_dreamKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Dream.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDream(Dream dream) async {
    await _prefs.setString(_dreamKey, jsonEncode(dream.toJson()));
  }

  // ---- Goals ----

  Future<List<Goal>> loadGoals() async {
    final raw = _prefs.getString(_goalsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final goals = decoded
          .map((e) => Goal.fromJson(e as Map<String, dynamic>))
          .toList();
      goals.sort((a, b) => a.order.compareTo(b.order));
      return goals;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveGoals(List<Goal> goals) async {
    await _prefs.setString(
      _goalsKey,
      jsonEncode(goals.map((g) => g.toJson()).toList()),
    );
  }

  // ---- Roadmap ----

  Future<Roadmap?> loadRoadmap() async {
    final raw = _prefs.getString(_roadmapKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Roadmap.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRoadmap(Roadmap roadmap) async {
    await _prefs.setString(_roadmapKey, jsonEncode(roadmap.toJson()));
  }

  Future<void> clearRoadmap() async {
    await _prefs.remove(_roadmapKey);
  }
}
