import 'workout_exercise.dart';

class Workout {
  final String id;
  final String name;
  final List<String> targetMuscles;
  final String difficulty;
  final int estimatedDuration; // in minutes
  final List<WorkoutExercise> exercises;
  final DateTime createdAt;

  Workout({
    required this.id,
    required this.name,
    required this.targetMuscles,
    required this.difficulty,
    required this.estimatedDuration,
    required this.exercises,
    required this.createdAt,
  });

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String,
      name: json['name'] as String,
      targetMuscles: List<String>.from(json['targetMuscles']),
      difficulty: json['difficulty'] as String,
      estimatedDuration: json['estimatedDuration'] as int,
      exercises: (json['exercises'] as List)
          .map((e) => WorkoutExercise.fromJson(e))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'targetMuscles': targetMuscles,
      'difficulty': difficulty,
      'estimatedDuration': estimatedDuration,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
