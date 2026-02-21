import 'exercise.dart';

class CustomWorkout {
  final String id;
  final String name;
  final String? description;
  final List<CustomExercise> exercises;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
  final int timesCompleted;

  CustomWorkout({
    required this.id,
    required this.name,
    this.description,
    required this.exercises,
    required this.createdAt,
    this.lastUsedAt,
    this.timesCompleted = 0,
  });

  CustomWorkout copyWith({
    String? id,
    String? name,
    String? description,
    List<CustomExercise>? exercises,
    DateTime? createdAt,
    DateTime? lastUsedAt,
    int? timesCompleted,
  }) {
    return CustomWorkout(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      exercises: exercises ?? this.exercises,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      timesCompleted: timesCompleted ?? this.timesCompleted,
    );
  }

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets);

  int get estimatedDuration {
    // Rough estimate: 2 minutes per set + rest time
    return exercises.fold(0, (sum, e) => sum + (e.sets * 2) + ((e.sets - 1) * (e.restSeconds ~/ 60)));
  }

  List<String> get targetMuscles {
    final muscles = <String>{};
    for (final e in exercises) {
      muscles.add(e.exercise.muscleGroup);
    }
    return muscles.toList();
  }

  factory CustomWorkout.fromJson(Map<String, dynamic> json) {
    return CustomWorkout(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      exercises: (json['exercises'] as List?)
              ?.map((e) => CustomExercise.fromJson(e))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      lastUsedAt: json['lastUsedAt'] != null
          ? DateTime.parse(json['lastUsedAt'])
          : null,
      timesCompleted: json['timesCompleted'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'lastUsedAt': lastUsedAt?.toIso8601String(),
      'timesCompleted': timesCompleted,
    };
  }
}

class CustomExercise {
  final Exercise exercise;
  final int sets;
  final int reps;
  final int restSeconds;
  final String? notes;

  CustomExercise({
    required this.exercise,
    required this.sets,
    required this.reps,
    this.restSeconds = 60,
    this.notes,
  });

  CustomExercise copyWith({
    Exercise? exercise,
    int? sets,
    int? reps,
    int? restSeconds,
    String? notes,
  }) {
    return CustomExercise(
      exercise: exercise ?? this.exercise,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      notes: notes ?? this.notes,
    );
  }

  factory CustomExercise.fromJson(Map<String, dynamic> json) {
    return CustomExercise(
      exercise: Exercise.fromJson(json['exercise']),
      sets: json['sets'] ?? 3,
      reps: json['reps'] ?? 10,
      restSeconds: json['restSeconds'] ?? 60,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exercise': exercise.toJson(),
      'sets': sets,
      'reps': reps,
      'restSeconds': restSeconds,
      'notes': notes,
    };
  }
}
