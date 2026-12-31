import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/run_entry.dart';
import '../models/user_profile.dart';

class StorageService {
  static const _runsKey = 'run_entries';
  static const _profileKey = 'user_profile';
  static const _welcomeCompleteKey = 'welcome_complete';

  Future<bool> isWelcomeComplete() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_welcomeCompleteKey) ?? false;
  }

  Future<bool> setWelcomeComplete() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setBool(_welcomeCompleteKey, true);
  }

  Future<List<RunEntry>> loadRuns() async {
    final preferences = await SharedPreferences.getInstance();
    final savedRuns = preferences.getString(_runsKey);
    if (savedRuns == null || savedRuns.isEmpty) {
      return <RunEntry>[];
    }

    final decoded = jsonDecode(savedRuns);
    if (decoded is! List) {
      throw const FormatException('Saved runs are not in the correct format.');
    }

    return decoded
        .map(
          (item) => RunEntry.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<bool> saveRuns(List<RunEntry> runs) async {
    final preferences = await SharedPreferences.getInstance();
    final jsonRuns = runs.map((run) => run.toJson()).toList();
    return preferences.setString(_runsKey, jsonEncode(jsonRuns));
  }

  Future<bool> deleteRuns() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.remove(_runsKey);
  }

  Future<UserProfile?> loadUserProfile() async {
    final preferences = await SharedPreferences.getInstance();
    final savedProfile = preferences.getString(_profileKey);
    if (savedProfile == null || savedProfile.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(savedProfile);
    if (decoded is! Map) {
      throw const FormatException(
        'Saved user profile is not in the correct format.',
      );
    }

    return UserProfile.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<bool> saveUserProfile(UserProfile profile) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<bool> deleteUserProfile() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.remove(_profileKey);
  }

  Future<bool> deleteAllData() async {
    final runsDeleted = await deleteRuns();
    final profileDeleted = await deleteUserProfile();
    final preferences = await SharedPreferences.getInstance();
    final welcomeDeleted = await preferences.remove(_welcomeCompleteKey);
    return runsDeleted && profileDeleted && welcomeDeleted;
  }
}
