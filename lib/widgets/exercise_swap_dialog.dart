import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../data/exercise_database.dart';
import '../utils/constants.dart';

class ExerciseSwapDialog extends StatefulWidget {
  final Exercise currentExercise;
  final Function(Exercise) onSwap;

  const ExerciseSwapDialog({
    super.key,
    required this.currentExercise,
    required this.onSwap,
  });

  @override
  State<ExerciseSwapDialog> createState() => _ExerciseSwapDialogState();
}

class _ExerciseSwapDialogState extends State<ExerciseSwapDialog> {
  String _searchQuery = '';
  String _selectedFilter = 'same_muscle';

  List<Exercise> get _filteredExercises {
    List<Exercise> exercises = ExerciseDatabase.exercises
        .where((e) => e.id != widget.currentExercise.id)
        .toList();

    // Apply filter
    switch (_selectedFilter) {
      case 'same_muscle':
        exercises = exercises
            .where((e) => e.muscleGroup == widget.currentExercise.muscleGroup)
            .toList();
        break;
      case 'same_equipment':
        exercises = exercises
            .where((e) => e.equipment == widget.currentExercise.equipment)
            .toList();
        break;
      case 'bodyweight':
        exercises = exercises.where((e) => e.equipment == 'Bodyweight').toList();
        break;
      case 'all':
        // No filter
        break;
    }

    // Apply search
    if (_searchQuery.isNotEmpty) {
      exercises = exercises
          .where((e) =>
              e.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              e.muscleGroup.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return exercises;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.background,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.swap_horiz, color: AppTheme.primary, size: 24),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Swap Exercise',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.foreground,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: AppTheme.foreground),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Replace: ${widget.currentExercise.name}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),

            // Search and filters
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Search bar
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
                  const SizedBox(height: 12),
                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('Same Muscle', 'same_muscle'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Same Equipment', 'same_equipment'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Bodyweight', 'bodyweight'),
                        const SizedBox(width: 8),
                        _buildFilterChip('All', 'all'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Exercise list
            Flexible(
              child: _filteredExercises.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48,
                            color: AppTheme.mutedForeground.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No exercises found',
                            style: TextStyle(color: AppTheme.mutedForeground),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredExercises.length,
                      itemBuilder: (context, index) {
                        final exercise = _filteredExercises[index];
                        return _buildExerciseItem(exercise);
                      },
                    ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : AppTheme.foreground,
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseItem(Exercise exercise) {
    return GestureDetector(
      onTap: () {
        widget.onSwap(exercise);
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getExerciseIcon(exercise.muscleGroup),
                color: AppTheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.foreground,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        exercise.muscleGroup,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          color: AppTheme.mutedForeground,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        exercise.equipment,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.mutedForeground,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getExerciseIcon(String muscleGroup) {
    switch (muscleGroup.toLowerCase()) {
      case 'chest':
        return Icons.fitness_center;
      case 'back':
        return Icons.accessibility_new;
      case 'legs':
        return Icons.directions_run;
      case 'shoulders':
        return Icons.accessibility;
      case 'biceps':
      case 'triceps':
        return Icons.sports_handball;
      case 'core':
        return Icons.self_improvement;
      default:
        return Icons.fitness_center;
    }
  }
}

// Show swap dialog
Future<Exercise?> showExerciseSwapDialog(
  BuildContext context,
  Exercise currentExercise,
) async {
  Exercise? selectedExercise;
  await showDialog(
    context: context,
    builder: (context) => ExerciseSwapDialog(
      currentExercise: currentExercise,
      onSwap: (exercise) => selectedExercise = exercise,
    ),
  );
  return selectedExercise;
}
