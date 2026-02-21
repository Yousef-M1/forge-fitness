import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/workout_program.dart';

class UserProvider extends ChangeNotifier {
  static const String _profileKey = 'user_profile';

  UserProfile _profile = UserProfile();
  bool _isInitialized = false;

  UserProfile get profile => _profile;
  bool get isInitialized => _isInitialized;
  bool get isOnboardingComplete => _profile.onboardingComplete;

  // Get current program
  WorkoutProgram? get currentProgram {
    return WorkoutPrograms.getById(_profile.selectedProgram);
  }

  // Get today's workout day
  ProgramDay? get todaysWorkout {
    final program = currentProgram;
    if (program == null) return null;

    final dayIndex = (_profile.currentDay - 1) % program.days.length;
    return program.days[dayIndex];
  }

  // Initialize and load saved profile
  Future<void> initialize() async {
    if (_isInitialized) return;

    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString(_profileKey);

    if (profileJson != null) {
      try {
        _profile = UserProfile.fromJson(jsonDecode(profileJson));
      } catch (e) {
        _profile = UserProfile();
      }
    }

    _isInitialized = true;
    notifyListeners();
  }

  // Save profile
  Future<void> saveProfile(UserProfile profile) async {
    _profile = profile;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));

    notifyListeners();
  }

  // Update specific profile fields
  Future<void> updateProfile({
    String? name,
    String? goal,
    String? experienceLevel,
    List<String>? equipment,
    int? daysPerWeek,
    String? selectedProgram,
    int? currentWeek,
    int? currentDay,
    DateTime? lastWorkoutDate,
    bool? onboardingComplete,
  }) async {
    _profile = _profile.copyWith(
      name: name,
      goal: goal,
      experienceLevel: experienceLevel,
      equipment: equipment,
      daysPerWeek: daysPerWeek,
      selectedProgram: selectedProgram,
      currentWeek: currentWeek,
      currentDay: currentDay,
      lastWorkoutDate: lastWorkoutDate,
      onboardingComplete: onboardingComplete,
    );

    await saveProfile(_profile);
  }

  // Advance to next workout day
  Future<void> completeWorkoutDay() async {
    final program = currentProgram;
    if (program == null) return;

    int nextDay = _profile.currentDay + 1;
    int nextWeek = _profile.currentWeek;

    // If we've completed all days in the program, start new week
    if (nextDay > program.daysPerWeek) {
      nextDay = 1;
      nextWeek++;
    }

    await updateProfile(
      currentDay: nextDay,
      currentWeek: nextWeek,
      lastWorkoutDate: DateTime.now(),
    );
  }

  // Reset program progress
  Future<void> resetProgress() async {
    await updateProfile(
      currentDay: 1,
      currentWeek: 1,
    );
  }

  // Clear all data (logout)
  Future<void> clearProfile() async {
    _profile = UserProfile();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);

    notifyListeners();
  }
}
