class ExerciseLog {
  final String exerciseId;
  final String exerciseName;
  final List<SetLog> sets;
  final DateTime completedAt;

  ExerciseLog({
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    required this.completedAt,
  });

  // Get total volume (weight x reps)
  double get totalVolume {
    return sets.fold(0.0, (sum, set) => sum + (set.weight * set.reps));
  }

  // Get max weight used
  double get maxWeight {
    if (sets.isEmpty) return 0;
    return sets.map((s) => s.weight).reduce((a, b) => a > b ? a : b);
  }

  factory ExerciseLog.fromJson(Map<String, dynamic> json) {
    return ExerciseLog(
      exerciseId: json['exerciseId'] ?? '',
      exerciseName: json['exerciseName'] ?? '',
      sets: (json['sets'] as List?)
              ?.map((s) => SetLog.fromJson(s))
              .toList() ??
          [],
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'sets': sets.map((s) => s.toJson()).toList(),
      'completedAt': completedAt.toIso8601String(),
    };
  }
}

class SetLog {
  final int setNumber;
  final double weight; // in kg or lbs based on user preference
  final int reps;
  final bool isCompleted;
  final bool isPR; // Personal Record

  SetLog({
    required this.setNumber,
    required this.weight,
    required this.reps,
    this.isCompleted = false,
    this.isPR = false,
  });

  SetLog copyWith({
    int? setNumber,
    double? weight,
    int? reps,
    bool? isCompleted,
    bool? isPR,
  }) {
    return SetLog(
      setNumber: setNumber ?? this.setNumber,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      isCompleted: isCompleted ?? this.isCompleted,
      isPR: isPR ?? this.isPR,
    );
  }

  factory SetLog.fromJson(Map<String, dynamic> json) {
    return SetLog(
      setNumber: json['setNumber'] ?? 1,
      weight: (json['weight'] ?? 0).toDouble(),
      reps: json['reps'] ?? 0,
      isCompleted: json['isCompleted'] ?? false,
      isPR: json['isPR'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'setNumber': setNumber,
      'weight': weight,
      'reps': reps,
      'isCompleted': isCompleted,
      'isPR': isPR,
    };
  }
}

class WorkoutLog {
  final String workoutId;
  final String workoutName;
  final List<String> targetMuscles;
  final List<ExerciseLog> exercises;
  final int durationMinutes;
  final int totalCalories;
  final DateTime startedAt;
  final DateTime completedAt;

  WorkoutLog({
    required this.workoutId,
    required this.workoutName,
    required this.targetMuscles,
    required this.exercises,
    required this.durationMinutes,
    required this.totalCalories,
    required this.startedAt,
    required this.completedAt,
  });

  // Get total volume
  double get totalVolume {
    return exercises.fold(0.0, (sum, ex) => sum + ex.totalVolume);
  }

  // Get total sets
  int get totalSets {
    return exercises.fold(0, (sum, ex) => sum + ex.sets.length);
  }

  // Get total reps
  int get totalReps {
    return exercises.fold(
        0, (sum, ex) => sum + ex.sets.fold(0, (s, set) => s + set.reps));
  }

  factory WorkoutLog.fromJson(Map<String, dynamic> json) {
    return WorkoutLog(
      workoutId: json['workoutId'] ?? '',
      workoutName: json['workoutName'] ?? '',
      targetMuscles: List<String>.from(json['targetMuscles'] ?? []),
      exercises: (json['exercises'] as List?)
              ?.map((e) => ExerciseLog.fromJson(e))
              .toList() ??
          [],
      durationMinutes: json['durationMinutes'] ?? 0,
      totalCalories: json['totalCalories'] ?? 0,
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'])
          : DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workoutId': workoutId,
      'workoutName': workoutName,
      'targetMuscles': targetMuscles,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'durationMinutes': durationMinutes,
      'totalCalories': totalCalories,
      'startedAt': startedAt.toIso8601String(),
      'completedAt': completedAt.toIso8601String(),
    };
  }
}

class PersonalRecord {
  final String exerciseId;
  final String exerciseName;
  final double weight;
  final int reps;
  final DateTime achievedAt;

  PersonalRecord({
    required this.exerciseId,
    required this.exerciseName,
    required this.weight,
    required this.reps,
    required this.achievedAt,
  });

  factory PersonalRecord.fromJson(Map<String, dynamic> json) {
    return PersonalRecord(
      exerciseId: json['exerciseId'] ?? '',
      exerciseName: json['exerciseName'] ?? '',
      weight: (json['weight'] ?? 0).toDouble(),
      reps: json['reps'] ?? 0,
      achievedAt: json['achievedAt'] != null
          ? DateTime.parse(json['achievedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'weight': weight,
      'reps': reps,
      'achievedAt': achievedAt.toIso8601String(),
    };
  }
}
