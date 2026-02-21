import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/workout.dart';
import '../models/exercise_log.dart';
import '../providers/workout_provider.dart';
import '../providers/user_provider.dart';
import '../utils/constants.dart';
import '../widgets/rest_timer.dart';
import '../widgets/exercise_detail_sheet.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  final Workout workout;

  const ActiveWorkoutScreen({
    super.key,
    required this.workout,
  });

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  int _currentExerciseIndex = 0;
  List<List<SetLog>> _exerciseSets = [];
  bool _showRestTimer = false;
  int _restSeconds = 60;
  DateTime? _workoutStartTime;

  @override
  void initState() {
    super.initState();
    _workoutStartTime = DateTime.now();
    _initializeSets();
  }

  void _initializeSets() {
    _exerciseSets = widget.workout.exercises.map((exercise) {
      return List.generate(
        exercise.sets,
        (index) => SetLog(
          setNumber: index + 1,
          weight: 0,
          reps: exercise.reps,
          isCompleted: false,
        ),
      );
    }).toList();
  }

  void _completeSet(int exerciseIndex, int setIndex, double weight, int reps) {
    setState(() {
      _exerciseSets[exerciseIndex][setIndex] = _exerciseSets[exerciseIndex][setIndex].copyWith(
        weight: weight,
        reps: reps,
        isCompleted: true,
      );
    });

    HapticFeedback.mediumImpact();

    // Check if all sets for current exercise are done
    final allSetsComplete = _exerciseSets[exerciseIndex].every((s) => s.isCompleted);

    if (allSetsComplete && exerciseIndex < widget.workout.exercises.length - 1) {
      // Show rest timer before next exercise
      _restSeconds = widget.workout.exercises[exerciseIndex].restSeconds;
      setState(() => _showRestTimer = true);
    }
  }

  void _onRestComplete() {
    setState(() {
      _showRestTimer = false;
      if (_currentExerciseIndex < widget.workout.exercises.length - 1) {
        _currentExerciseIndex++;
      }
    });
  }

  void _skipRest() {
    setState(() {
      _showRestTimer = false;
      if (_currentExerciseIndex < widget.workout.exercises.length - 1) {
        _currentExerciseIndex++;
      }
    });
  }

  bool get _isWorkoutComplete {
    return _exerciseSets.every((sets) => sets.every((s) => s.isCompleted));
  }

  int get _completedSetsCount {
    return _exerciseSets.fold(0, (sum, sets) => sum + sets.where((s) => s.isCompleted).length);
  }

  int get _totalSetsCount {
    return _exerciseSets.fold(0, (sum, sets) => sum + sets.length);
  }

  void _finishWorkout() async {
    final provider = context.read<WorkoutProvider>();
    final userProvider = context.read<UserProvider>();

    // Create exercise logs
    final exerciseLogs = <ExerciseLog>[];
    for (int i = 0; i < widget.workout.exercises.length; i++) {
      final exercise = widget.workout.exercises[i];
      exerciseLogs.add(ExerciseLog(
        exerciseId: exercise.exercise.id,
        exerciseName: exercise.exercise.name,
        sets: _exerciseSets[i],
        completedAt: DateTime.now(),
      ));
    }

    // Calculate actual duration
    final duration = DateTime.now().difference(_workoutStartTime!).inMinutes;

    // Complete the workout with weight data
    final newPRs = await provider.completeWorkoutWithData(
      exerciseLogs: exerciseLogs,
      durationMinutes: duration > 0 ? duration : 1,
    );

    // Advance to next day in program
    await userProvider.completeWorkoutDay();

    // Get newly unlocked achievements
    final newAchievements = provider.newlyUnlockedAchievements
        .map((a) => a.name)
        .toList();

    if (mounted) {
      // Show completion dialog with PRs and achievements
      _showCompletionDialog(newPRs: newPRs, newAchievements: newAchievements);
      provider.clearNewlyUnlocked();
    }
  }

  void _showCompletionDialog({
    List<String> newPRs = const [],
    List<String> newAchievements = const [],
  }) {
    final duration = DateTime.now().difference(_workoutStartTime!).inMinutes;
    final totalVolume = _exerciseSets.fold<double>(
      0,
      (sum, sets) => sum + sets.fold<int>(0, (s, set) => s + (set.weight * set.reps).toInt()),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.celebration,
                  color: AppTheme.accent,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Workout Complete!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Great job finishing your ${widget.workout.targetMuscles.first} workout!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.mutedForeground,
                ),
              ),
              const SizedBox(height: 24),
              // Stats
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn(Icons.timer, '$duration', 'Minutes'),
                    _buildStatColumn(Icons.fitness_center, '$_totalSetsCount', 'Sets'),
                    _buildStatColumn(Icons.monitor_weight, '${totalVolume.toInt()}', 'Volume'),
                  ],
                ),
              ),
              // Personal Records
              if (newPRs.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primary.withValues(alpha: 0.2),
                        AppTheme.accent.withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.emoji_events, color: AppTheme.primary, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'New PR${newPRs.length > 1 ? 's' : ''}!',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...newPRs.map((pr) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          pr,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.foreground,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )),
                    ],
                  ),
                ),
              ],
              // Achievements
              if (newAchievements.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.accent.withValues(alpha: 0.2),
                        AppTheme.accent.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.military_tech, color: AppTheme.accent, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'Achievement${newAchievements.length > 1 ? 's' : ''} Unlocked!',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...newAchievements.map((achievement) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle, color: AppTheme.accent, size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                achievement,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.foreground,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.foreground,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.mutedForeground,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showRestTimer) {
      final nextExercise = _currentExerciseIndex < widget.workout.exercises.length - 1
          ? widget.workout.exercises[_currentExerciseIndex + 1].exercise.name
          : 'Finish Workout';

      return Scaffold(
        backgroundColor: AppTheme.background,
        body: RestTimerOverlay(
          seconds: _restSeconds,
          nextExercise: nextExercise,
          onComplete: _onRestComplete,
          onSkip: _skipRest,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.foreground),
          onPressed: () => _showExitConfirmation(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.workout.targetMuscles.first,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.foreground,
              ),
            ),
            Text(
              '$_completedSetsCount / $_totalSetsCount sets',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.mutedForeground,
              ),
            ),
          ],
        ),
        actions: [
          if (_isWorkoutComplete)
            TextButton(
              onPressed: _finishWorkout,
              child: const Text(
                'Finish',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: _completedSetsCount / _totalSetsCount,
            backgroundColor: AppTheme.secondary,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            minHeight: 4,
          ),

          // Exercise tabs
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: widget.workout.exercises.length,
              itemBuilder: (context, index) {
                final isActive = index == _currentExerciseIndex;
                final isComplete = _exerciseSets[index].every((s) => s.isCompleted);

                return GestureDetector(
                  onTap: () => setState(() => _currentExerciseIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppTheme.primary
                          : isComplete
                              ? AppTheme.accent.withValues(alpha: 0.2)
                              : AppTheme.card,
                      borderRadius: BorderRadius.circular(20),
                      border: isComplete && !isActive
                          ? Border.all(color: AppTheme.accent)
                          : null,
                    ),
                    child: Row(
                      children: [
                        if (isComplete && !isActive)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Icon(
                              Icons.check_circle,
                              size: 16,
                              color: AppTheme.accent,
                            ),
                          ),
                        Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isActive
                                ? Colors.white
                                : isComplete
                                    ? AppTheme.accent
                                    : AppTheme.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Current exercise
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildExerciseCard(),
            ),
          ),

          // Finish button
          if (_isWorkoutComplete)
            Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: _finishWorkout,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.accent, AppTheme.accent.withValues(alpha: 0.8)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Complete Workout',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard() {
    final exercise = widget.workout.exercises[_currentExerciseIndex];
    final sets = _exerciseSets[_currentExerciseIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Exercise header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      exercise.exercise.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.foreground,
                      ),
                    ),
                  ),
                  // Info button to show exercise details with GIF
                  GestureDetector(
                    onTap: () {
                      showExerciseDetail(context, exercise.exercise);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.info_outline,
                        color: AppTheme.primary,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildInfoChip(Icons.repeat, '${exercise.sets} sets'),
                  const SizedBox(width: 12),
                  _buildInfoChip(Icons.tag, '${exercise.reps} reps'),
                  const SizedBox(width: 12),
                  _buildInfoChip(Icons.timer, '${exercise.restSeconds}s rest'),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Sets
        const Text(
          'Sets',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.foreground,
          ),
        ),
        const SizedBox(height: 12),

        ...sets.asMap().entries.map((entry) {
          final index = entry.key;
          final set = entry.value;
          return _buildSetRow(index, set);
        }),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppTheme.mutedForeground),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.mutedForeground,
          ),
        ),
      ],
    );
  }

  Widget _buildSetRow(int setIndex, SetLog set) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: set.isCompleted
            ? AppTheme.accent.withValues(alpha: 0.1)
            : AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: set.isCompleted ? AppTheme.accent : AppTheme.border,
        ),
      ),
      child: Row(
        children: [
          // Set number
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: set.isCompleted ? AppTheme.accent : AppTheme.secondary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: set.isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : Text(
                      '${setIndex + 1}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.mutedForeground,
                      ),
                    ),
            ),
          ),

          const SizedBox(width: 16),

          // Weight input
          Expanded(
            child: GestureDetector(
              onTap: set.isCompleted
                  ? null
                  : () => _showWeightInput(setIndex, set),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      set.weight > 0 ? '${set.weight}' : '-',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.foreground,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'kg',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Reps
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.secondary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Text(
                  '${set.reps}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
                const SizedBox(width: 4),
                const Text(
                  'reps',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.mutedForeground,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Complete button
          if (!set.isCompleted)
            GestureDetector(
              onTap: () => _showWeightInput(setIndex, set),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showWeightInput(int setIndex, SetLog set) {
    double weight = set.weight > 0 ? set.weight : 20;
    int reps = set.reps;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Log Set',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
                const SizedBox(height: 24),

                // Weight
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => setModalState(() => weight = (weight - 2.5).clamp(0, 500)),
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppTheme.primary,
                      iconSize: 36,
                    ),
                    const SizedBox(width: 16),
                    Column(
                      children: [
                        Text(
                          weight.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.foreground,
                          ),
                        ),
                        const Text(
                          'kg',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: () => setModalState(() => weight = (weight + 2.5).clamp(0, 500)),
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppTheme.primary,
                      iconSize: 36,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Reps
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => setModalState(() => reps = (reps - 1).clamp(1, 100)),
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppTheme.accent,
                      iconSize: 32,
                    ),
                    const SizedBox(width: 16),
                    Column(
                      children: [
                        Text(
                          '$reps',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.foreground,
                          ),
                        ),
                        const Text(
                          'reps',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: () => setModalState(() => reps = (reps + 1).clamp(1, 100)),
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppTheme.accent,
                      iconSize: 32,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Complete button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _completeSet(_currentExerciseIndex, setIndex, weight, reps);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Complete Set',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'End Workout?',
          style: TextStyle(color: AppTheme.foreground),
        ),
        content: const Text(
          'Your progress will be lost if you exit now.',
          style: TextStyle(color: AppTheme.mutedForeground),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Keep Going',
              style: TextStyle(color: AppTheme.mutedForeground),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'End Workout',
              style: TextStyle(color: AppTheme.destructive),
            ),
          ),
        ],
      ),
    );
  }
}
