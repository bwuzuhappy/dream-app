import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/achievement.dart';
import '../models/community.dart';
import '../models/connection.dart';
import '../models/dream.dart';
import '../models/goal.dart';
import '../models/learning_path.dart';
import '../models/mentorship_request.dart';
import '../models/portfolio.dart';
import '../models/project.dart';
import '../models/roadmap.dart';
import '../models/skill_progress.dart';
import '../models/user_profile.dart';
import 'mentorship/mentor_safety_service.dart';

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
  static const String _learningPathKey = 'learning_path_v1';
  static const String _skillProgressKey = 'skill_progress_v1';
  static const String _projectsKey = 'projects_v1';
  static const String _portfolioKey = 'portfolio_prefs_v1';
  static const String _achievementsKey = 'achievements_v1';
  static const String _savedMentorsKey = 'saved_mentors_v1';
  static const String _blockedMentorsKey = 'blocked_mentors_v1';
  static const String _mentorshipRequestsKey = 'mentorship_requests_v1';
  static const String _mentorReportsKey = 'mentor_reports_v1';
  static const String _communityMembershipsKey = 'community_memberships_v1';
  static const String _connectionsKey = 'connections_v1';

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

  // ---- Learning Path ----

  Future<LearningPath?> loadLearningPath() async {
    final raw = _prefs.getString(_learningPathKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return LearningPath.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLearningPath(LearningPath path) async {
    await _prefs.setString(_learningPathKey, jsonEncode(path.toJson()));
  }

  Future<void> clearLearningPath() async {
    await _prefs.remove(_learningPathKey);
  }

  // ---- Skill progress ----

  Future<List<SkillProgress>> loadSkillProgress() async {
    final raw = _prefs.getString(_skillProgressKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => SkillProgress.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSkillProgress(List<SkillProgress> progress) async {
    await _prefs.setString(
      _skillProgressKey,
      jsonEncode(progress.map((p) => p.toJson()).toList()),
    );
  }

  // ---- Projects ----

  Future<List<Project>> loadProjects() async {
    final raw = _prefs.getString(_projectsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Project.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveProjects(List<Project> projects) async {
    await _prefs.setString(
      _projectsKey,
      jsonEncode(projects.map((p) => p.toJson()).toList()),
    );
  }

  // ---- Portfolio preferences ----

  Future<PortfolioPrefs?> loadPortfolioPrefs() async {
    final raw = _prefs.getString(_portfolioKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return PortfolioPrefs.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> savePortfolioPrefs(PortfolioPrefs prefs) async {
    await _prefs.setString(_portfolioKey, jsonEncode(prefs.toJson()));
  }

  Future<void> clearPortfolioPrefs() async {
    await _prefs.remove(_portfolioKey);
  }

  // ---- Achievements ----

  Future<List<Achievement>> loadAchievements() async {
    final raw = _prefs.getString(_achievementsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Achievement.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAchievements(List<Achievement> achievements) async {
    await _prefs.setString(
      _achievementsKey,
      jsonEncode(achievements.map((a) => a.toJson()).toList()),
    );
  }

  // ---- Mentorship / Community (Batch 06) ----

  Future<List<String>> loadSavedMentorIds() async {
    final raw = _prefs.getString(_savedMentorsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<String>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSavedMentorIds(List<String> ids) async {
    await _prefs.setString(_savedMentorsKey, jsonEncode(ids));
  }

  Future<List<String>> loadBlockedMentorIds() async {
    final raw = _prefs.getString(_blockedMentorsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<String>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBlockedMentorIds(List<String> ids) async {
    await _prefs.setString(_blockedMentorsKey, jsonEncode(ids));
  }

  Future<List<MentorshipRequest>> loadMentorshipRequests() async {
    final raw = _prefs.getString(_mentorshipRequestsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => MentorshipRequest.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMentorshipRequests(List<MentorshipRequest> requests) async {
    await _prefs.setString(
      _mentorshipRequestsKey,
      jsonEncode(requests.map((r) => r.toJson()).toList()),
    );
  }

  Future<List<MentorReport>> loadMentorReports() async {
    final raw = _prefs.getString(_mentorReportsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => MentorReport.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMentorReports(List<MentorReport> reports) async {
    await _prefs.setString(
      _mentorReportsKey,
      jsonEncode(reports.map((r) => r.toJson()).toList()),
    );
  }

  Future<List<CommunityMembership>> loadCommunityMemberships() async {
    final raw = _prefs.getString(_communityMembershipsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => CommunityMembership.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCommunityMemberships(
    List<CommunityMembership> memberships,
  ) async {
    await _prefs.setString(
      _communityMembershipsKey,
      jsonEncode(memberships.map((m) => m.toJson()).toList()),
    );
  }

  Future<List<Connection>> loadConnections() async {
    final raw = _prefs.getString(_connectionsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Connection.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveConnections(List<Connection> connections) async {
    await _prefs.setString(
      _connectionsKey,
      jsonEncode(connections.map((c) => c.toJson()).toList()),
    );
  }
}
