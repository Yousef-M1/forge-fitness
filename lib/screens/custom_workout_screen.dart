import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/exercise.dart';
import '../models/custom_workout.dart';
import '../data/exercise_database.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class CustomWorkoutScreen extends StatefulWidget {
  final CustomWorkout? existingWorkout;

  const CustomWorkoutScreen({
    super.key,
    this.existingWorkout,
  });

  @override
  State<CustomWorkoutScreen> createState() => _CustomWorkoutScreenState();
}

class _CustomWorkoutScreenState extends State<CustomWorkoutScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  List<CustomExercise> _exercises = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingWorkout != null) {
      _nameController.text = widget.existingWorkout!.name;
      _descriptionController.text = widget.existingWorkout!.description ?? '';
      _exercises = List.from(widget.existingWorkout!.exercises);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addExercise() async {
    final exercise = await _showExercisePicker();
    if (exercise != null) {
      setState(() {
        _exercises.add(CustomExercise(
          exercise: exercise,
          sets: exercise.defaultSets,
          reps: exercise.defaultReps,
        ));
      });
    }
  }

  void _removeExercise(int index) {
    setState(() {
      _exercises.removeAt(index);
    });
    HapticFeedback.lightImpact();
  }

  void _editExercise(int index) async {
    final result = await _showExerciseEditor(_exercises[index]);
    if (result != null) {
      setState(() {
        _exercises[index] = result;
      });
    }
  }

  void _reorderExercise(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final exercise = _exercises.removeAt(oldIndex);
      _exercises.insert(newIndex, exercise);
    });
  }

  Future<Exercise?> _showExercisePicker() async {
    return showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _ExercisePickerSheet(),
    );
  }

  Future<CustomExercise?> _showExerciseEditor(CustomExercise exercise) async {
    return showModalBottomSheet<CustomExercise>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _ExerciseEditorSheet(exercise: exercise),
    );
  }

  Future<void> _saveWorkout() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a workout name')),
      );
      return;
    }

    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one exercise')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final storage = await StorageService.getInstance();
    final workout = CustomWorkout(
      id: widget.existingWorkout?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      exercises: _exercises,
      createdAt: widget.existingWorkout?.createdAt ?? DateTime.now(),
      lastUsedAt: widget.existingWorkout?.lastUsedAt,
      timesCompleted: widget.existingWorkout?.timesCompleted ?? 0,
    );

    if (widget.existingWorkout != null) {
      await storage.updateCustomWorkout(workout);
    } else {
      await storage.addCustomWorkout(workout);
    }

    if (mounted) {
      Navigator.pop(context, workout);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.existingWorkout != null ? 'Edit Workout' : 'Create Workout',
          style: const TextStyle(
            color: AppTheme.foreground,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveWorkout,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.primary,
                    ),
                  )
                : const Text(
                    'Save',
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
          // Form fields
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Name field
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(color: AppTheme.foreground),
                    decoration: const InputDecoration(
                      labelText: 'Workout Name',
                      labelStyle: TextStyle(color: AppTheme.mutedForeground),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Description field
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: TextField(
                    controller: _descriptionController,
                    style: const TextStyle(color: AppTheme.foreground),
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      labelStyle: TextStyle(color: AppTheme.mutedForeground),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Summary
          if (_exercises.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem('Exercises', '${_exercises.length}'),
                    _buildSummaryItem('Sets', '${_exercises.fold(0, (sum, e) => sum + e.sets)}'),
                    _buildSummaryItem('Est. Time', '~${_estimatedDuration()} min'),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Exercises header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Exercises',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
                GestureDetector(
                  onTap: _addExercise,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Colors.white, size: 18),
                        SizedBox(width: 4),
                        Text(
                          'Add',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Exercise list
          Expanded(
            child: _exercises.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.fitness_center,
                          size: 64,
                          color: AppTheme.mutedForeground.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No exercises yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tap + Add to get started',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _exercises.length,
                    onReorder: _reorderExercise,
                    itemBuilder: (context, index) {
                      final exercise = _exercises[index];
                      return _buildExerciseItem(exercise, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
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

  Widget _buildExerciseItem(CustomExercise exercise, int index) {
    return Container(
      key: ValueKey(exercise.exercise.id + index.toString()),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          // Drag handle
          const Icon(
            Icons.drag_handle,
            color: AppTheme.mutedForeground,
            size: 24,
          ),
          const SizedBox(width: 12),
          // Exercise info
          Expanded(
            child: GestureDetector(
              onTap: () => _editExercise(index),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.exercise.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.foreground,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${exercise.sets} sets × ${exercise.reps} reps • ${exercise.restSeconds}s rest',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Delete button
          IconButton(
            onPressed: () => _removeExercise(index),
            icon: const Icon(Icons.delete_outline),
            color: AppTheme.destructive,
          ),
        ],
      ),
    );
  }

  int _estimatedDuration() {
    return _exercises.fold(0, (sum, e) => sum + (e.sets * 2) + ((e.sets - 1) * (e.restSeconds ~/ 60)));
  }
}

// Exercise picker sheet
class _ExercisePickerSheet extends StatefulWidget {
  const _ExercisePickerSheet();

  @override
  State<_ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<_ExercisePickerSheet> {
  String _searchQuery = '';
  String _selectedMuscle = 'All';

  final List<String> _muscleGroups = [
    'All',
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Core',
  ];

  List<Exercise> get _filteredExercises {
    var exercises = ExerciseDatabase.exercises;

    if (_selectedMuscle != 'All') {
      exercises = exercises.where((e) => e.muscleGroup == _selectedMuscle).toList();
    }

    if (_searchQuery.isNotEmpty) {
      exercises = exercises
          .where((e) => e.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return exercises;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              const Text(
                'Add Exercise',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: AppTheme.foreground),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              style: const TextStyle(color: AppTheme.foreground),
              decoration: const InputDecoration(
                icon: Icon(Icons.search, color: AppTheme.mutedForeground),
                hintText: 'Search exercises...',
                hintStyle: TextStyle(color: AppTheme.mutedForeground),
                border: InputBorder.none,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Muscle filter
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _muscleGroups.length,
              itemBuilder: (context, index) {
                final muscle = _muscleGroups[index];
                final isSelected = muscle == _selectedMuscle;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMuscle = muscle),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primary : AppTheme.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        muscle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : AppTheme.foreground,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Exercise list
          Expanded(
            child: ListView.builder(
              itemCount: _filteredExercises.length,
              itemBuilder: (context, index) {
                final exercise = _filteredExercises[index];
                return ListTile(
                  onTap: () => Navigator.pop(context, exercise),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.fitness_center, color: AppTheme.primary),
                  ),
                  title: Text(
                    exercise.name,
                    style: const TextStyle(
                      color: AppTheme.foreground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    '${exercise.muscleGroup} • ${exercise.equipment}',
                    style: const TextStyle(color: AppTheme.mutedForeground),
                  ),
                  trailing: const Icon(Icons.add_circle_outline, color: AppTheme.primary),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Exercise editor sheet
class _ExerciseEditorSheet extends StatefulWidget {
  final CustomExercise exercise;

  const _ExerciseEditorSheet({required this.exercise});

  @override
  State<_ExerciseEditorSheet> createState() => _ExerciseEditorSheetState();
}

class _ExerciseEditorSheetState extends State<_ExerciseEditorSheet> {
  late int _sets;
  late int _reps;
  late int _rest;

  @override
  void initState() {
    super.initState();
    _sets = widget.exercise.sets;
    _reps = widget.exercise.reps;
    _rest = widget.exercise.restSeconds;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.exercise.exercise.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 24),

          // Sets
          _buildAdjustRow('Sets', _sets, (v) => setState(() => _sets = v), 1, 10),
          const SizedBox(height: 16),

          // Reps
          _buildAdjustRow('Reps', _reps, (v) => setState(() => _reps = v), 1, 50),
          const SizedBox(height: 16),

          // Rest
          _buildAdjustRow('Rest (sec)', _rest, (v) => setState(() => _rest = v), 15, 300, step: 15),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  widget.exercise.copyWith(
                    sets: _sets,
                    reps: _reps,
                    restSeconds: _rest,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Update',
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

  Widget _buildAdjustRow(String label, int value, Function(int) onChanged, int min, int max, {int step = 1}) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: AppTheme.foreground,
            ),
          ),
        ),
        IconButton(
          onPressed: value > min ? () => onChanged(value - step) : null,
          icon: const Icon(Icons.remove_circle_outline),
          color: AppTheme.primary,
        ),
        SizedBox(
          width: 60,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
        ),
        IconButton(
          onPressed: value < max ? () => onChanged(value + step) : null,
          icon: const Icon(Icons.add_circle_outline),
          color: AppTheme.primary,
        ),
      ],
    );
  }
}
