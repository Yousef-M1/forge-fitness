import 'package:uuid/uuid.dart';
import '../data/exercise_database.dart';
import '../data/workout_templates.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';

class WorkoutGeneratorService {
  final _uuid = const Uuid();

  /// Generate a structured workout based on program, day, and location
  Workout generateWorkout({
    required String programId,
    required int dayNumber,
    required String dayName,
    required String workoutLocation, // 'gym' or 'home'
    required String fitnessLevel,
    bool includeWarmup = true,
    bool includeCooldown = true,
  }) {
    final template = WorkoutTemplates.getTemplate(programId, dayNumber);
    final selectedExercises = <WorkoutExercise>[];

    // Add warmup
    if (includeWarmup) {
      final warmupExercise = ExerciseDatabase.getByMuscleGroup('Warmup').first;
      selectedExercises.add(WorkoutExercise(
        exercise: warmupExercise,
        sets: 1,
        reps: warmupExercise.defaultReps,
        duration: warmupExercise.defaultDuration,
        restSeconds: 30,
      ));
    }

    // Get exercises from template
    if (template != null) {
      final exerciseIds = workoutLocation == 'gym'
          ? template.gymExercises
          : template.homeExercises;

      for (final exerciseId in exerciseIds) {
        final exercise = _getExerciseById(exerciseId);
        if (exercise != null) {
          final adjustedSetsReps = _adjustSetsReps(exercise, fitnessLevel);
          selectedExercises.add(WorkoutExercise(
            exercise: exercise,
            sets: adjustedSetsReps['sets']!,
            reps: adjustedSetsReps['reps']!,
            duration: exercise.defaultDuration,
            restSeconds: _getRestTime(fitnessLevel),
          ));
        }
      }
    }

    // Add cooldown
    if (includeCooldown) {
      final cooldownExercise = ExerciseDatabase.getByMuscleGroup('Cooldown').first;
      selectedExercises.add(WorkoutExercise(
        exercise: cooldownExercise,
        sets: 1,
        reps: cooldownExercise.defaultReps,
        duration: cooldownExercise.defaultDuration,
        restSeconds: 0,
      ));
    }

    // Calculate estimated duration (4 min per exercise average)
    final estimatedDuration = selectedExercises.length * 4;

    return Workout(
      id: _uuid.v4(),
      name: dayName,
      targetMuscles: _getMusclesFromTemplate(template, dayName),
      difficulty: fitnessLevel,
      estimatedDuration: estimatedDuration,
      exercises: selectedExercises,
      createdAt: DateTime.now(),
    );
  }

  Exercise? _getExerciseById(String id) {
    try {
      return ExerciseDatabase.exercises.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  List<String> _getMusclesFromTemplate(WorkoutTemplate? template, String dayName) {
    if (template == null) {
      return ['Full Body'];
    }

    // Extract muscle groups from day name
    final name = dayName.toLowerCase();
    if (name.contains('push')) return ['Chest', 'Shoulders', 'Triceps'];
    if (name.contains('pull')) return ['Back', 'Biceps'];
    if (name.contains('leg')) return ['Legs'];
    if (name.contains('upper')) return ['Chest', 'Back', 'Shoulders'];
    if (name.contains('lower')) return ['Legs', 'Core'];
    if (name.contains('chest')) return ['Chest'];
    if (name.contains('back')) return ['Back'];
    if (name.contains('shoulder')) return ['Shoulders'];
    if (name.contains('arm')) return ['Biceps', 'Triceps'];
    if (name.contains('squat')) return ['Legs'];
    if (name.contains('bench')) return ['Chest', 'Triceps'];
    if (name.contains('deadlift')) return ['Back', 'Legs'];
    if (name.contains('press')) return ['Shoulders'];
    if (name.contains('full body')) return ['Full Body'];

    return ['Full Body'];
  }

  Map<String, int> _adjustSetsReps(Exercise exercise, String fitnessLevel) {
    switch (fitnessLevel.toLowerCase()) {
      case 'beginner':
        return {
          'sets': (exercise.defaultSets * 0.75).round().clamp(2, 3),
          'reps': exercise.defaultReps,
        };
      case 'advanced':
        return {
          'sets': (exercise.defaultSets * 1.25).round().clamp(3, 5),
          'reps': (exercise.defaultReps * 1.1).round(),
        };
      case 'intermediate':
      default:
        return {
          'sets': exercise.defaultSets,
          'reps': exercise.defaultReps,
        };
    }
  }

  int _getRestTime(String fitnessLevel) {
    switch (fitnessLevel.toLowerCase()) {
      case 'beginner':
        return 90;
      case 'advanced':
        return 60;
      case 'intermediate':
      default:
        return 75;
    }
  }

  /// Generate a quick workout for a specific muscle group
  Workout generateQuickWorkout({
    required String muscleGroup,
    required String workoutLocation,
    required String fitnessLevel,
    bool includeWarmup = true,
    bool includeCooldown = true,
  }) {
    final template = WorkoutTemplates.getQuickWorkout(muscleGroup);
    final selectedExercises = <WorkoutExercise>[];

    // Add warmup
    if (includeWarmup) {
      final warmupExercise = ExerciseDatabase.getByMuscleGroup('Warmup').first;
      selectedExercises.add(WorkoutExercise(
        exercise: warmupExercise,
        sets: 1,
        reps: warmupExercise.defaultReps,
        duration: warmupExercise.defaultDuration,
        restSeconds: 30,
      ));
    }

    // Get exercises from template
    if (template != null) {
      final exerciseIds = workoutLocation == 'gym'
          ? template.gymExercises
          : template.homeExercises;

      for (final exerciseId in exerciseIds) {
        final exercise = _getExerciseById(exerciseId);
        if (exercise != null) {
          final adjustedSetsReps = _adjustSetsReps(exercise, fitnessLevel);
          selectedExercises.add(WorkoutExercise(
            exercise: exercise,
            sets: adjustedSetsReps['sets']!,
            reps: adjustedSetsReps['reps']!,
            duration: exercise.defaultDuration,
            restSeconds: _getRestTime(fitnessLevel),
          ));
        }
      }
    }

    // Add cooldown
    if (includeCooldown) {
      final cooldownExercise = ExerciseDatabase.getByMuscleGroup('Cooldown').first;
      selectedExercises.add(WorkoutExercise(
        exercise: cooldownExercise,
        sets: 1,
        reps: cooldownExercise.defaultReps,
        duration: cooldownExercise.defaultDuration,
        restSeconds: 0,
      ));
    }

    // Calculate estimated duration
    final estimatedDuration = selectedExercises.length * 4;

    // Format muscle group name
    String displayMuscle = muscleGroup[0].toUpperCase() + muscleGroup.substring(1);

    return Workout(
      id: _uuid.v4(),
      name: '$displayMuscle Workout',
      targetMuscles: [displayMuscle],
      difficulty: fitnessLevel,
      estimatedDuration: estimatedDuration,
      exercises: selectedExercises,
      createdAt: DateTime.now(),
    );
  }
}
