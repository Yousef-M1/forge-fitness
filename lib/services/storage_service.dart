import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout.dart';
import '../models/user_stats.dart';
import '../models/exercise_log.dart';
import '../models/body_stats.dart';
import '../models/achievement.dart';
import '../models/custom_workout.dart';

class StorageService {
  static const String _workoutHistoryKey = 'workout_history';
  static const String _userStatsKey = 'user_stats';
  static const String _savedWorkoutsKey = 'saved_workouts';
  static const String _workoutLogsKey = 'workout_logs';
  static const String _personalRecordsKey = 'personal_records';
  static const String _bodyStatsKey = 'body_stats';
  static const String _achievementsKey = 'achievements';
  static const String _customWorkoutsKey = 'custom_workouts';

  static StorageService? _instance;
  late SharedPreferences _prefs;

  StorageService._();

  static Future<StorageService> getInstance() async {
    if (_instance == null) {
      _instance = StorageService._();
      await _instance!._init();
    }
    return _instance!;
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Workout History
  Future<void> saveWorkoutHistory(List<Workout> workouts) async {
    final jsonList = workouts.map((w) => w.toJson()).toList();
    await _prefs.setString(_workoutHistoryKey, jsonEncode(jsonList));
  }

  List<Workout> loadWorkoutHistory() {
    final jsonString = _prefs.getString(_workoutHistoryKey);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => Workout.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // User Stats
  Future<void> saveUserStats(UserStats stats) async {
    await _prefs.setString(_userStatsKey, jsonEncode(stats.toJson()));
  }

  UserStats loadUserStats() {
    final jsonString = _prefs.getString(_userStatsKey);
    if (jsonString == null) return UserStats();

    try {
      return UserStats.fromJson(jsonDecode(jsonString));
    } catch (e) {
      return UserStats();
    }
  }

  // Saved Workouts (favorites)
  Future<void> saveSavedWorkouts(List<Workout> workouts) async {
    final jsonList = workouts.map((w) => w.toJson()).toList();
    await _prefs.setString(_savedWorkoutsKey, jsonEncode(jsonList));
  }

  List<Workout> loadSavedWorkouts() {
    final jsonString = _prefs.getString(_savedWorkoutsKey);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => Workout.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Workout Logs (with weight data)
  Future<void> saveWorkoutLogs(List<WorkoutLog> logs) async {
    final jsonList = logs.map((l) => l.toJson()).toList();
    await _prefs.setString(_workoutLogsKey, jsonEncode(jsonList));
  }

  List<WorkoutLog> loadWorkoutLogs() {
    final jsonString = _prefs.getString(_workoutLogsKey);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => WorkoutLog.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addWorkoutLog(WorkoutLog log) async {
    final logs = loadWorkoutLogs();
    logs.insert(0, log); // Add to beginning (most recent first)
    // Keep only last 100 workout logs
    if (logs.length > 100) {
      logs.removeRange(100, logs.length);
    }
    await saveWorkoutLogs(logs);
  }

  // Personal Records
  Future<void> savePersonalRecords(Map<String, PersonalRecord> records) async {
    final jsonMap = records.map((key, value) => MapEntry(key, value.toJson()));
    await _prefs.setString(_personalRecordsKey, jsonEncode(jsonMap));
  }

  Map<String, PersonalRecord> loadPersonalRecords() {
    final jsonString = _prefs.getString(_personalRecordsKey);
    if (jsonString == null) return {};

    try {
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return jsonMap.map((key, value) => MapEntry(key, PersonalRecord.fromJson(value)));
    } catch (e) {
      return {};
    }
  }

  Future<bool> checkAndUpdatePR(String exerciseId, String exerciseName, double weight, int reps) async {
    final records = loadPersonalRecords();
    final existingPR = records[exerciseId];

    // Check if this is a new PR (higher weight at same or more reps, or same weight with more reps)
    bool isNewPR = false;
    if (existingPR == null) {
      isNewPR = true;
    } else if (weight > existingPR.weight) {
      isNewPR = true;
    } else if (weight == existingPR.weight && reps > existingPR.reps) {
      isNewPR = true;
    }

    if (isNewPR) {
      records[exerciseId] = PersonalRecord(
        exerciseId: exerciseId,
        exerciseName: exerciseName,
        weight: weight,
        reps: reps,
        achievedAt: DateTime.now(),
      );
      await savePersonalRecords(records);
    }

    return isNewPR;
  }

  // Body Stats
  Future<void> saveBodyStats(List<BodyStats> stats) async {
    final jsonList = stats.map((s) => s.toJson()).toList();
    await _prefs.setString(_bodyStatsKey, jsonEncode(jsonList));
  }

  List<BodyStats> loadBodyStats() {
    final jsonString = _prefs.getString(_bodyStatsKey);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => BodyStats.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addBodyStats(BodyStats stats) async {
    final allStats = loadBodyStats();
    allStats.insert(0, stats);
    // Keep last 365 entries (1 year of daily logs)
    if (allStats.length > 365) {
      allStats.removeRange(365, allStats.length);
    }
    await saveBodyStats(allStats);
  }

  // Achievements
  Future<void> saveAchievements(Map<String, Achievement> achievements) async {
    final jsonMap = achievements.map((key, value) => MapEntry(key, value.toJson()));
    await _prefs.setString(_achievementsKey, jsonEncode(jsonMap));
  }

  Map<String, Achievement> loadAchievements() {
    final jsonString = _prefs.getString(_achievementsKey);
    if (jsonString == null) return {};

    try {
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return jsonMap.map((key, value) => MapEntry(key, Achievement.fromJson(value)));
    } catch (e) {
      return {};
    }
  }

  // Custom Workouts
  Future<void> saveCustomWorkouts(List<CustomWorkout> workouts) async {
    final jsonList = workouts.map((w) => w.toJson()).toList();
    await _prefs.setString(_customWorkoutsKey, jsonEncode(jsonList));
  }

  List<CustomWorkout> loadCustomWorkouts() {
    final jsonString = _prefs.getString(_customWorkoutsKey);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => CustomWorkout.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addCustomWorkout(CustomWorkout workout) async {
    final workouts = loadCustomWorkouts();
    workouts.insert(0, workout);
    await saveCustomWorkouts(workouts);
  }

  Future<void> updateCustomWorkout(CustomWorkout workout) async {
    final workouts = loadCustomWorkouts();
    final index = workouts.indexWhere((w) => w.id == workout.id);
    if (index != -1) {
      workouts[index] = workout;
      await saveCustomWorkouts(workouts);
    }
  }

  Future<void> deleteCustomWorkout(String workoutId) async {
    final workouts = loadCustomWorkouts();
    workouts.removeWhere((w) => w.id == workoutId);
    await saveCustomWorkouts(workouts);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _prefs.remove(_workoutHistoryKey);
    await _prefs.remove(_userStatsKey);
    await _prefs.remove(_savedWorkoutsKey);
    await _prefs.remove(_workoutLogsKey);
    await _prefs.remove(_personalRecordsKey);
    await _prefs.remove(_bodyStatsKey);
    await _prefs.remove(_achievementsKey);
    await _prefs.remove(_customWorkoutsKey);
  }
}
