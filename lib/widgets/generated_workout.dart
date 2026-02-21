import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../models/exercise.dart';
import '../screens/active_workout_screen.dart';
import '../utils/constants.dart';
import 'exercise_detail_sheet.dart';

class GeneratedWorkoutView extends StatefulWidget {
  final Workout workout;
  final VoidCallback onReset;

  const GeneratedWorkoutView({
    super.key,
    required this.workout,
    required this.onReset,
  });

  @override
  State<GeneratedWorkoutView> createState() => _GeneratedWorkoutViewState();
}

class _GeneratedWorkoutViewState extends State<GeneratedWorkoutView> {
  final Set<int> _completedExercises = {};

  void _toggleExercise(int index) {
    setState(() {
      if (_completedExercises.contains(index)) {
        _completedExercises.remove(index);
      } else {
        _completedExercises.add(index);
      }
    });
  }

  double get _progress =>
      _completedExercises.length / widget.workout.exercises.length;

  bool get _isWorkoutComplete =>
      _completedExercises.length == widget.workout.exercises.length;

  void _startWorkout() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActiveWorkoutScreen(workout: widget.workout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Workout Header Card
        _buildHeaderCard(),
        const SizedBox(height: 16),

        // Exercise List
        ...widget.workout.exercises.asMap().entries.map((entry) {
          final index = entry.key;
          final workoutExercise = entry.value;
          final isCompleted = _completedExercises.contains(index);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildExerciseCard(
              index: index,
              exercise: workoutExercise.exercise,
              sets: workoutExercise.sets,
              reps: workoutExercise.reps,
              rest: '${workoutExercise.restSeconds}s',
              isCompleted: isCompleted,
              onTap: () => _toggleExercise(index),
            ),
          );
        }),

        const SizedBox(height: 8),

        // Start/Complete Workout Button
        _buildActionButton(),
        const SizedBox(height: 16),

        // Summary Card
        _buildSummaryCard(),
      ],
    );
  }

  Widget _buildHeaderCard() {
    final estimatedCalories = widget.workout.estimatedDuration *
        (widget.workout.difficulty == 'high'
            ? 12
            : widget.workout.difficulty == 'medium'
                ? 9
                : 6);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withValues(alpha: 0.2),
            AppTheme.accent.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.workout.targetMuscles.first} Day',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.foreground,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.workout.difficulty[0].toUpperCase()}${widget.workout.difficulty.substring(1)} Intensity',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: widget.onReset,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.secondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.refresh,
                    color: AppTheme.mutedForeground,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildInfoChip(Icons.timer_outlined, '${widget.workout.estimatedDuration} min'),
              const SizedBox(width: 16),
              _buildInfoChip(Icons.local_fire_department, '~$estimatedCalories cal'),
            ],
          ),
          const SizedBox(height: 16),
          // Progress Bar
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tap exercises to mark complete',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                  Text(
                    '${_completedExercises.length}/${widget.workout.exercises.length} exercises',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 8,
                  backgroundColor: AppTheme.secondary,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _isWorkoutComplete ? AppTheme.accent : AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 18),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.foreground,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseCard({
    required int index,
    required Exercise exercise,
    required int sets,
    required int reps,
    required String rest,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppTheme.accent.withValues(alpha: 0.1)
              : AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: isCompleted
              ? Border.all(color: AppTheme.accent.withValues(alpha: 0.3))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Number/Check indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isCompleted ? AppTheme.accent : AppTheme.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 24,
                      )
                    : Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 16),
            // Exercise info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.foreground,
                      decoration:
                          isCompleted ? TextDecoration.lineThrough : null,
                      decorationColor: AppTheme.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '$sets sets',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '$reps reps',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '$rest rest',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Info button to show exercise details with GIF
            GestureDetector(
              onTap: () {
                showExerciseDetail(context, exercise);
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.play_circle_outline,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    return GestureDetector(
      onTap: _startWorkout,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.accent,
              AppTheme.accent.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accent.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.play_arrow,
              color: Colors.white,
              size: 24,
            ),
            SizedBox(width: 8),
            Text(
              'Start Workout',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final totalSets = widget.workout.exercises.fold<int>(
      0,
      (sum, e) => sum + e.sets,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Workout Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalSets',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                    const Text(
                      'Total Sets',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.workout.exercises.length}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accent,
                      ),
                    ),
                    const Text(
                      'Exercises',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
