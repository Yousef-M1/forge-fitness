import 'exercise.dart';

class WorkoutExercise {
  final Exercise exercise;
  final int sets;
  final int reps;
  final int? duration; // in seconds, for timed exercises
  final int restSeconds;
  bool isCompleted;

  WorkoutExercise({
    required this.exercise,
    required this.sets,
    required this.reps,
    this.duration,
    this.restSeconds = 60,
    this.isCompleted = false,
  });

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      exercise: Exercise.fromJson(json['exercise']),
      sets: json['sets'] as int,
      reps: json['reps'] as int,
      duration: json['duration'] as int?,
      restSeconds: json['restSeconds'] as int? ?? 60,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exercise': exercise.toJson(),
      'sets': sets,
      'reps': reps,
      'duration': duration,
      'restSeconds': restSeconds,
      'isCompleted': isCompleted,
    };
  }

  WorkoutExercise copyWith({
    Exercise? exercise,
    int? sets,
    int? reps,
    int? duration,
    int? restSeconds,
    bool? isCompleted,
  }) {
    return WorkoutExercise(
      exercise: exercise ?? this.exercise,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      duration: duration ?? this.duration,
      restSeconds: restSeconds ?? this.restSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
