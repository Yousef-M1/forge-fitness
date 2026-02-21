class UserStats {
  final int totalWorkouts;
  final int totalCalories;
  final int totalMinutes;
  final int currentStreak;
  final int longestStreak;
  final int mostCaloriesInDay;
  final int longestWorkoutMinutes;
  final List<String> workoutDates; // Store dates as ISO strings for streak calc
  final Map<String, int> weeklyWorkouts; // day -> count for current week
  final Map<String, int> weeklyCalories; // day -> calories for current week

  UserStats({
    this.totalWorkouts = 0,
    this.totalCalories = 0,
    this.totalMinutes = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.mostCaloriesInDay = 0,
    this.longestWorkoutMinutes = 0,
    List<String>? workoutDates,
    Map<String, int>? weeklyWorkouts,
    Map<String, int>? weeklyCalories,
  })  : workoutDates = workoutDates ?? [],
        weeklyWorkouts = weeklyWorkouts ?? {},
        weeklyCalories = weeklyCalories ?? {};

  UserStats copyWith({
    int? totalWorkouts,
    int? totalCalories,
    int? totalMinutes,
    int? currentStreak,
    int? longestStreak,
    int? mostCaloriesInDay,
    int? longestWorkoutMinutes,
    List<String>? workoutDates,
    Map<String, int>? weeklyWorkouts,
    Map<String, int>? weeklyCalories,
  }) {
    return UserStats(
      totalWorkouts: totalWorkouts ?? this.totalWorkouts,
      totalCalories: totalCalories ?? this.totalCalories,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      mostCaloriesInDay: mostCaloriesInDay ?? this.mostCaloriesInDay,
      longestWorkoutMinutes: longestWorkoutMinutes ?? this.longestWorkoutMinutes,
      workoutDates: workoutDates ?? this.workoutDates,
      weeklyWorkouts: weeklyWorkouts ?? this.weeklyWorkouts,
      weeklyCalories: weeklyCalories ?? this.weeklyCalories,
    );
  }

  factory UserStats.fromJson(Map<String, dynamic> json) {
    // Properly cast Map values to int
    Map<String, int> parseIntMap(dynamic data) {
      if (data == null) return {};
      final map = data as Map<String, dynamic>;
      return map.map((key, value) => MapEntry(key, (value as num).toInt()));
    }

    return UserStats(
      totalWorkouts: (json['totalWorkouts'] as num?)?.toInt() ?? 0,
      totalCalories: (json['totalCalories'] as num?)?.toInt() ?? 0,
      totalMinutes: (json['totalMinutes'] as num?)?.toInt() ?? 0,
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
      mostCaloriesInDay: (json['mostCaloriesInDay'] as num?)?.toInt() ?? 0,
      longestWorkoutMinutes: (json['longestWorkoutMinutes'] as num?)?.toInt() ?? 0,
      workoutDates: List<String>.from(json['workoutDates'] ?? []),
      weeklyWorkouts: parseIntMap(json['weeklyWorkouts']),
      weeklyCalories: parseIntMap(json['weeklyCalories']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalWorkouts': totalWorkouts,
      'totalCalories': totalCalories,
      'totalMinutes': totalMinutes,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'mostCaloriesInDay': mostCaloriesInDay,
      'longestWorkoutMinutes': longestWorkoutMinutes,
      'workoutDates': workoutDates,
      'weeklyWorkouts': weeklyWorkouts,
      'weeklyCalories': weeklyCalories,
    };
  }

  // Get workouts this week
  int get workoutsThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

    return workoutDates.where((dateStr) {
      final date = DateTime.parse(dateStr);
      return date.isAfter(startDate.subtract(const Duration(days: 1)));
    }).length;
  }

  // Get calories this week
  int get caloriesThisWeek {
    int total = 0;
    weeklyCalories.forEach((key, value) {
      total += value;
    });
    return total;
  }

  // Get minutes this week
  int get minutesThisWeek {
    // Calculate from weekly data or estimate
    return (workoutsThisWeek * 45); // Average 45 min per workout
  }
}
