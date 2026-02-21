import 'package:flutter/foundation.dart';
import '../models/user_preferences.dart';
import '../models/workout.dart';
import '../models/user_stats.dart';
import '../models/exercise_log.dart';
import '../models/body_stats.dart';
import '../models/achievement.dart';
import '../services/workout_generator_service.dart';
import '../services/storage_service.dart';

class WorkoutProvider extends ChangeNotifier {
  final WorkoutGeneratorService _generatorService = WorkoutGeneratorService();
  StorageService? _storageService;

  UserPreferences _preferences = UserPreferences();
  Workout? _currentWorkout;
  List<Workout> _workoutHistory = [];
  List<Workout> _savedWorkouts = [];
  List<WorkoutLog> _workoutLogs = [];
  Map<String, PersonalRecord> _personalRecords = {};
  List<BodyStats> _bodyStats = [];
  Map<String, Achievement> _achievements = {};
  final List<Achievement> _newlyUnlockedAchievements = [];
  UserStats _userStats = UserStats();
  bool _isGenerating = false;
  bool _isInitialized = false;

  UserPreferences get preferences => _preferences;
  Workout? get currentWorkout => _currentWorkout;
  List<Workout> get workoutHistory => _workoutHistory;
  List<Workout> get savedWorkouts => _savedWorkouts;
  List<WorkoutLog> get workoutLogs => _workoutLogs;
  Map<String, PersonalRecord> get personalRecords => _personalRecords;
  List<BodyStats> get bodyStats => _bodyStats;
  Map<String, Achievement> get achievements => _achievements;
  List<Achievement> get newlyUnlockedAchievements => _newlyUnlockedAchievements;
  UserStats get userStats => _userStats;
  bool get isGenerating => _isGenerating;
  bool get isInitialized => _isInitialized;

  // Initialize storage and load data
  Future<void> initialize() async {
    if (_isInitialized) return;

    _storageService = await StorageService.getInstance();
    _workoutHistory = _storageService!.loadWorkoutHistory();
    _savedWorkouts = _storageService!.loadSavedWorkouts();
    _workoutLogs = _storageService!.loadWorkoutLogs();
    _personalRecords = _storageService!.loadPersonalRecords();
    _bodyStats = _storageService!.loadBodyStats();
    _achievements = _storageService!.loadAchievements();
    _userStats = _storageService!.loadUserStats();

    // Initialize achievements if empty
    if (_achievements.isEmpty) {
      _initializeAchievements();
    }

    _isInitialized = true;
    notifyListeners();
  }

  void _initializeAchievements() {
    for (final achievement in Achievements.getAll()) {
      _achievements[achievement.id] = achievement;
    }
  }

  void updatePreferences(UserPreferences newPreferences) {
    _preferences = newPreferences;
    notifyListeners();
  }

  void updateFitnessLevel(String level) {
    _preferences = _preferences.copyWith(fitnessLevel: level);
    notifyListeners();
  }

  void updateWorkoutDuration(int duration) {
    _preferences = _preferences.copyWith(workoutDuration: duration);
    notifyListeners();
  }

  void updateEquipment(List<String> equipment) {
    _preferences = _preferences.copyWith(availableEquipment: equipment);
    notifyListeners();
  }

  void toggleMuscleGroup(String muscle) {
    final current = List<String>.from(_preferences.preferredMuscleGroups);
    if (current.contains(muscle)) {
      current.remove(muscle);
    } else {
      current.add(muscle);
    }
    _preferences = _preferences.copyWith(preferredMuscleGroups: current);
    notifyListeners();
  }

  /// Generate a structured workout for a specific program day
  Future<void> generateProgramWorkout({
    required String programId,
    required int dayNumber,
    required String dayName,
    required String workoutLocation,
    required String fitnessLevel,
  }) async {
    _isGenerating = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _currentWorkout = _generatorService.generateWorkout(
      programId: programId,
      dayNumber: dayNumber,
      dayName: dayName,
      workoutLocation: workoutLocation,
      fitnessLevel: fitnessLevel,
      includeWarmup: _preferences.includeWarmup,
      includeCooldown: _preferences.includeCooldown,
    );

    _isGenerating = false;
    notifyListeners();
  }

  /// Generate a quick workout for a specific muscle group
  Future<void> generateQuickWorkout({
    required String muscleGroup,
    required String workoutLocation,
    required String fitnessLevel,
  }) async {
    _isGenerating = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _currentWorkout = _generatorService.generateQuickWorkout(
      muscleGroup: muscleGroup,
      workoutLocation: workoutLocation,
      fitnessLevel: fitnessLevel,
      includeWarmup: _preferences.includeWarmup,
      includeCooldown: _preferences.includeCooldown,
    );

    _isGenerating = false;
    notifyListeners();
  }

  void markExerciseComplete(int index) {
    if (_currentWorkout != null && index < _currentWorkout!.exercises.length) {
      _currentWorkout!.exercises[index].isCompleted = true;
      notifyListeners();
    }
  }

  // Complete workout and update stats
  Future<void> completeWorkout() async {
    if (_currentWorkout == null) return;

    final workout = _currentWorkout!;
    final now = DateTime.now();
    final todayStr = DateTime(now.year, now.month, now.day).toIso8601String();

    // Calculate calories for this workout (rough estimate)
    int calories = _calculateCalories(workout);

    // Add to history
    _workoutHistory.insert(0, workout);

    // Update workout dates for streak
    final workoutDates = List<String>.from(_userStats.workoutDates);
    if (!workoutDates.contains(todayStr)) {
      workoutDates.add(todayStr);
    }

    // Calculate streak
    int currentStreak = _calculateStreak(workoutDates);
    int longestStreak = currentStreak > _userStats.longestStreak
        ? currentStreak
        : _userStats.longestStreak;

    // Update weekly data
    final weekday = _getWeekdayKey(now.weekday);
    final weeklyWorkouts = Map<String, int>.from(_userStats.weeklyWorkouts);
    final weeklyCalories = Map<String, int>.from(_userStats.weeklyCalories);

    weeklyWorkouts[weekday] = (weeklyWorkouts[weekday] ?? 0) + 1;
    weeklyCalories[weekday] = (weeklyCalories[weekday] ?? 0) + calories;

    // Check personal records
    int mostCaloriesInDay = calories > _userStats.mostCaloriesInDay
        ? calories
        : _userStats.mostCaloriesInDay;
    int longestWorkoutMinutes = workout.estimatedDuration > _userStats.longestWorkoutMinutes
        ? workout.estimatedDuration
        : _userStats.longestWorkoutMinutes;

    // Update stats
    _userStats = _userStats.copyWith(
      totalWorkouts: _userStats.totalWorkouts + 1,
      totalCalories: _userStats.totalCalories + calories,
      totalMinutes: _userStats.totalMinutes + workout.estimatedDuration,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      mostCaloriesInDay: mostCaloriesInDay,
      longestWorkoutMinutes: longestWorkoutMinutes,
      workoutDates: workoutDates,
      weeklyWorkouts: weeklyWorkouts,
      weeklyCalories: weeklyCalories,
    );

    // Save to storage
    if (_storageService != null) {
      await _storageService!.saveWorkoutHistory(_workoutHistory);
      await _storageService!.saveUserStats(_userStats);
    }

    _currentWorkout = null;
    notifyListeners();
  }

  int _calculateCalories(Workout workout) {
    // Base calories per minute based on intensity
    double caloriesPerMinute;
    switch (workout.difficulty) {
      case 'low':
        caloriesPerMinute = 5.0;
        break;
      case 'high':
        caloriesPerMinute = 10.0;
        break;
      default:
        caloriesPerMinute = 7.5;
    }

    return (workout.estimatedDuration * caloriesPerMinute).round();
  }

  int _calculateStreak(List<String> workoutDates) {
    if (workoutDates.isEmpty) return 0;

    // Sort dates descending
    final dates = workoutDates
        .map((s) => DateTime.parse(s))
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    // Check if last workout was today or yesterday
    final lastWorkout = DateTime(dates[0].year, dates[0].month, dates[0].day);
    if (lastWorkout.isBefore(yesterday)) {
      return 0; // Streak broken
    }

    int streak = 1;
    DateTime checkDate = lastWorkout;

    for (int i = 1; i < dates.length; i++) {
      final workoutDate = DateTime(dates[i].year, dates[i].month, dates[i].day);
      final expectedPrevDay = checkDate.subtract(const Duration(days: 1));

      if (workoutDate.isAtSameMomentAs(expectedPrevDay)) {
        streak++;
        checkDate = workoutDate;
      } else if (workoutDate.isAtSameMomentAs(checkDate)) {
        // Same day, skip
        continue;
      } else {
        break; // Gap in dates
      }
    }

    return streak;
  }

  String _getWeekdayKey(int weekday) {
    const days = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
    return days[weekday - 1];
  }

  // Save workout to favorites
  Future<void> saveWorkout(Workout workout) async {
    if (!_savedWorkouts.any((w) => w.id == workout.id)) {
      _savedWorkouts.add(workout);
      if (_storageService != null) {
        await _storageService!.saveSavedWorkouts(_savedWorkouts);
      }
      notifyListeners();
    }
  }

  // Remove from favorites
  Future<void> unsaveWorkout(String workoutId) async {
    _savedWorkouts.removeWhere((w) => w.id == workoutId);
    if (_storageService != null) {
      await _storageService!.saveSavedWorkouts(_savedWorkouts);
    }
    notifyListeners();
  }

  bool isWorkoutSaved(String workoutId) {
    return _savedWorkouts.any((w) => w.id == workoutId);
  }

  void clearCurrentWorkout() {
    _currentWorkout = null;
    notifyListeners();
  }

  int get completedExercisesCount {
    if (_currentWorkout == null) return 0;
    return _currentWorkout!.exercises.where((e) => e.isCompleted).length;
  }

  double get workoutProgress {
    if (_currentWorkout == null || _currentWorkout!.exercises.isEmpty) return 0;
    return completedExercisesCount / _currentWorkout!.exercises.length;
  }

  // Reset weekly stats (call at start of new week)
  void resetWeeklyStats() {
    _userStats = _userStats.copyWith(
      weeklyWorkouts: {},
      weeklyCalories: {},
    );
    notifyListeners();
  }

  // Complete workout with detailed exercise logs (weight data)
  Future<List<String>> completeWorkoutWithData({
    required List<ExerciseLog> exerciseLogs,
    required int durationMinutes,
  }) async {
    if (_currentWorkout == null) return [];

    final workout = _currentWorkout!;
    final now = DateTime.now();
    final todayStr = DateTime(now.year, now.month, now.day).toIso8601String();
    List<String> newPRs = [];

    // Calculate calories
    int calories = _calculateCalories(workout);

    // Check for personal records
    for (final log in exerciseLogs) {
      for (final set in log.sets) {
        if (set.isCompleted && set.weight > 0) {
          final isPR = await _storageService?.checkAndUpdatePR(
            log.exerciseId,
            log.exerciseName,
            set.weight,
            set.reps,
          );
          if (isPR == true) {
            newPRs.add('${log.exerciseName}: ${set.weight}kg x ${set.reps}');
          }
        }
      }
    }

    // Reload personal records after updates
    if (_storageService != null) {
      _personalRecords = _storageService!.loadPersonalRecords();
    }

    // Create workout log
    final workoutLog = WorkoutLog(
      workoutId: workout.id,
      workoutName: '${workout.targetMuscles.first} Day',
      targetMuscles: workout.targetMuscles,
      exercises: exerciseLogs,
      durationMinutes: durationMinutes,
      totalCalories: calories,
      startedAt: now.subtract(Duration(minutes: durationMinutes)),
      completedAt: now,
    );

    // Save workout log
    if (_storageService != null) {
      await _storageService!.addWorkoutLog(workoutLog);
      _workoutLogs = _storageService!.loadWorkoutLogs();
    }

    // Add to history
    _workoutHistory.insert(0, workout);

    // Update workout dates for streak
    final workoutDates = List<String>.from(_userStats.workoutDates);
    if (!workoutDates.contains(todayStr)) {
      workoutDates.add(todayStr);
    }

    // Calculate streak
    int currentStreak = _calculateStreak(workoutDates);
    int longestStreak = currentStreak > _userStats.longestStreak
        ? currentStreak
        : _userStats.longestStreak;

    // Update weekly data
    final weekday = _getWeekdayKey(now.weekday);
    final weeklyWorkouts = Map<String, int>.from(_userStats.weeklyWorkouts);
    final weeklyCalories = Map<String, int>.from(_userStats.weeklyCalories);

    weeklyWorkouts[weekday] = (weeklyWorkouts[weekday] ?? 0) + 1;
    weeklyCalories[weekday] = (weeklyCalories[weekday] ?? 0) + calories;

    // Update personal bests
    int mostCaloriesInDay = calories > _userStats.mostCaloriesInDay
        ? calories
        : _userStats.mostCaloriesInDay;
    int longestWorkoutMinutes = durationMinutes > _userStats.longestWorkoutMinutes
        ? durationMinutes
        : _userStats.longestWorkoutMinutes;

    // Update stats
    _userStats = _userStats.copyWith(
      totalWorkouts: _userStats.totalWorkouts + 1,
      totalCalories: _userStats.totalCalories + calories,
      totalMinutes: _userStats.totalMinutes + durationMinutes,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      mostCaloriesInDay: mostCaloriesInDay,
      longestWorkoutMinutes: longestWorkoutMinutes,
      workoutDates: workoutDates,
      weeklyWorkouts: weeklyWorkouts,
      weeklyCalories: weeklyCalories,
    );

    // Save to storage
    if (_storageService != null) {
      await _storageService!.saveWorkoutHistory(_workoutHistory);
      await _storageService!.saveUserStats(_userStats);
    }

    // Check achievements
    await checkAchievements(newPRsCount: newPRs.length);

    _currentWorkout = null;
    notifyListeners();

    return newPRs;
  }

  // Get recent PRs (last 5)
  List<PersonalRecord> getRecentPRs() {
    final prs = _personalRecords.values.toList();
    prs.sort((a, b) => b.achievedAt.compareTo(a.achievedAt));
    return prs.take(5).toList();
  }

  // Get PR for specific exercise
  PersonalRecord? getPRForExercise(String exerciseId) {
    return _personalRecords[exerciseId];
  }

  // ============ BODY STATS ============

  // Add new body stats entry
  Future<void> addBodyStatsEntry(BodyStats stats) async {
    _bodyStats.insert(0, stats);
    if (_storageService != null) {
      await _storageService!.saveBodyStats(_bodyStats);
    }
    notifyListeners();
  }

  // Get weight history for chart
  List<Map<String, dynamic>> getWeightHistory({int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _bodyStats
        .where((s) => s.weight != null && s.date.isAfter(cutoff))
        .map((s) => {'date': s.date, 'weight': s.weight})
        .toList()
        .reversed
        .toList();
  }

  // Get latest body stats
  BodyStats? get latestBodyStats => _bodyStats.isNotEmpty ? _bodyStats.first : null;

  // ============ ACHIEVEMENTS ============

  // Check and update achievements based on current stats
  Future<List<Achievement>> checkAchievements({int newPRsCount = 0}) async {
    _newlyUnlockedAchievements.clear();
    final now = DateTime.now();

    // Check workout achievements
    _checkAchievement('first_workout', _userStats.totalWorkouts, now);
    _checkAchievement('workouts_10', _userStats.totalWorkouts, now);
    _checkAchievement('workouts_25', _userStats.totalWorkouts, now);
    _checkAchievement('workouts_50', _userStats.totalWorkouts, now);
    _checkAchievement('workouts_100', _userStats.totalWorkouts, now);

    // Check streak achievements
    _checkAchievement('streak_3', _userStats.longestStreak, now);
    _checkAchievement('streak_7', _userStats.longestStreak, now);
    _checkAchievement('streak_14', _userStats.longestStreak, now);
    _checkAchievement('streak_30', _userStats.longestStreak, now);

    // Check strength achievements (PRs)
    final prCount = _personalRecords.length;
    _checkAchievement('first_pr', prCount, now);
    _checkAchievement('prs_5', prCount, now);
    _checkAchievement('prs_10', prCount, now);
    _checkAchievement('prs_25', prCount, now);

    // Check consistency achievements
    if (now.hour < 8) {
      _checkAchievement('early_bird', 1, now);
    }
    if (now.hour >= 21) {
      _checkAchievement('night_owl', 1, now);
    }
    _checkWeekendWarrior(now);

    // Check milestone achievements
    _checkAchievement('calories_1000', _userStats.totalCalories, now);
    _checkAchievement('calories_10000', _userStats.totalCalories, now);
    _checkAchievement('minutes_500', _userStats.totalMinutes, now);
    _checkAchievement('minutes_1000', _userStats.totalMinutes, now);

    // Save achievements
    if (_storageService != null && _newlyUnlockedAchievements.isNotEmpty) {
      await _storageService!.saveAchievements(_achievements);
    }

    notifyListeners();
    return _newlyUnlockedAchievements;
  }

  void _checkAchievement(String id, int currentValue, DateTime now) {
    final achievement = _achievements[id];
    if (achievement == null || achievement.isUnlocked) return;

    if (currentValue >= achievement.targetValue) {
      _achievements[id] = achievement.copyWith(
        isUnlocked: true,
        unlockedAt: now,
        currentProgress: currentValue,
      );
      _newlyUnlockedAchievements.add(_achievements[id]!);
    } else {
      _achievements[id] = achievement.copyWith(currentProgress: currentValue);
    }
  }

  void _checkWeekendWarrior(DateTime now) {
    final achievement = _achievements['weekend_warrior'];
    if (achievement == null || achievement.isUnlocked) return;

    // Check if we have workouts on both Saturday and Sunday this week
    final startOfWeek = now.subtract(Duration(days: now.weekday));
    final saturday = startOfWeek.add(const Duration(days: 6));
    final sunday = startOfWeek.add(const Duration(days: 7));

    bool hasSaturday = false;
    bool hasSunday = false;

    for (final dateStr in _userStats.workoutDates) {
      final date = DateTime.parse(dateStr);
      if (date.year == saturday.year &&
          date.month == saturday.month &&
          date.day == saturday.day) {
        hasSaturday = true;
      }
      if (date.year == sunday.year &&
          date.month == sunday.month &&
          date.day == sunday.day) {
        hasSunday = true;
      }
    }

    if (hasSaturday && hasSunday) {
      _achievements['weekend_warrior'] = achievement.copyWith(
        isUnlocked: true,
        unlockedAt: now,
        currentProgress: 1,
      );
      _newlyUnlockedAchievements.add(_achievements['weekend_warrior']!);
    }
  }

  // Get all achievements sorted by category
  List<Achievement> getAllAchievements() {
    final list = _achievements.values.toList();
    list.sort((a, b) {
      // Unlocked first, then by category
      if (a.isUnlocked != b.isUnlocked) {
        return a.isUnlocked ? -1 : 1;
      }
      return a.category.index.compareTo(b.category.index);
    });
    return list;
  }

  // Get unlocked achievements
  List<Achievement> getUnlockedAchievements() {
    return _achievements.values.where((a) => a.isUnlocked).toList();
  }

  // Get achievement progress percentage
  double get achievementProgress {
    if (_achievements.isEmpty) return 0;
    final unlocked = _achievements.values.where((a) => a.isUnlocked).length;
    return unlocked / _achievements.length;
  }

  // Clear newly unlocked (after showing to user)
  void clearNewlyUnlocked() {
    _newlyUnlockedAchievements.clear();
  }

  // ============ PROGRESS DATA FOR CHARTS ============

  // Get exercise progress data (weight over time for specific exercise)
  List<Map<String, dynamic>> getExerciseProgress(String exerciseId, {int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final progress = <Map<String, dynamic>>[];

    for (final log in _workoutLogs) {
      if (log.completedAt.isBefore(cutoff)) continue;

      for (final exercise in log.exercises) {
        if (exercise.exerciseId == exerciseId) {
          final maxWeight = exercise.maxWeight;
          if (maxWeight > 0) {
            progress.add({
              'date': log.completedAt,
              'weight': maxWeight,
              'volume': exercise.totalVolume,
            });
          }
        }
      }
    }

    progress.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
    return progress;
  }

  // Get all exercises that have been logged with weights
  List<Map<String, String>> getLoggedExercises() {
    final exercises = <String, String>{};

    for (final log in _workoutLogs) {
      for (final exercise in log.exercises) {
        if (exercise.maxWeight > 0) {
          exercises[exercise.exerciseId] = exercise.exerciseName;
        }
      }
    }

    return exercises.entries
        .map((e) => {'id': e.key, 'name': e.value})
        .toList();
  }
}
