import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/exercise.dart';
import '../services/exercisedb_service.dart';
import '../utils/constants.dart';

class ExerciseDetailSheet extends StatefulWidget {
  final Exercise exercise;
  final VoidCallback? onSwap;

  const ExerciseDetailSheet({
    super.key,
    required this.exercise,
    this.onSwap,
  });

  @override
  State<ExerciseDetailSheet> createState() => _ExerciseDetailSheetState();
}

class _ExerciseDetailSheetState extends State<ExerciseDetailSheet> {
  String? _gifUrl;
  bool _isLoadingGif = true;
  bool _gifLoadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadExerciseGif();
  }

  Future<void> _loadExerciseGif() async {
    // First check if exercise already has an animation URL
    if (widget.exercise.animationUrl != null && widget.exercise.animationUrl!.isNotEmpty) {
      setState(() {
        _gifUrl = widget.exercise.animationUrl;
        _isLoadingGif = false;
      });
      return;
    }

    // Try to fetch from ExerciseDB API
    final exerciseDBService = ExerciseDBService();
    final gifUrl = await exerciseDBService.getExerciseGif(widget.exercise.name);

    if (mounted) {
      setState(() {
        _gifUrl = gifUrl;
        _isLoadingGif = false;
        _gifLoadFailed = gifUrl == null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Exercise name and swap button
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.exercise.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.foreground,
                      ),
                    ),
                  ),
                  if (widget.onSwap != null)
                    GestureDetector(
                      onTap: widget.onSwap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.swap_horiz, color: AppTheme.primary, size: 18),
                            SizedBox(width: 4),
                            Text(
                              'Swap',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // Tags
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildTag(widget.exercise.muscleGroup, Icons.fitness_center),
                  _buildTag(widget.exercise.equipment, Icons.sports_gymnastics),
                  _buildTag(widget.exercise.difficulty, Icons.speed),
                ],
              ),

              const SizedBox(height: 24),

              // Exercise Animation/GIF
              _buildExerciseAnimation(),

              const SizedBox(height: 24),

              // Instructions
              const Text(
                'Instructions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.exercise.instructions,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppTheme.foreground,
                  ),
                ),
              ),

              // Tips
              if (widget.exercise.tips.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  'Tips',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
                const SizedBox(height: 12),
                ...widget.exercise.tips.map((tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: AppTheme.accent,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tip,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.foreground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],

              // Secondary muscles
              if (widget.exercise.secondaryMuscles.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  'Also Works',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.exercise.secondaryMuscles
                      .map((muscle) => _buildSecondaryMuscleTag(muscle))
                      .toList(),
                ),
              ],

              // Default sets/reps
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary.withValues(alpha: 0.1),
                      AppTheme.accent.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildDefaultStat('Sets', '${widget.exercise.defaultSets}'),
                    Container(width: 1, height: 40, color: AppTheme.border),
                    _buildDefaultStat('Reps', '${widget.exercise.defaultReps}'),
                    if (widget.exercise.defaultDuration != null) ...[
                      Container(width: 1, height: 40, color: AppTheme.border),
                      _buildDefaultStat('Duration', '${widget.exercise.defaultDuration}s'),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseAnimation() {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        color: AppTheme.secondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: _buildAnimationContent(),
      ),
    );
  }

  Widget _buildAnimationContent() {
    if (_isLoadingGif) {
      return _buildLoadingState();
    }

    if (_gifUrl != null && _gifUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: _gifUrl!,
        fit: BoxFit.contain,
        placeholder: (context, url) => _buildLoadingState(),
        errorWidget: (context, url, error) => _buildPlaceholder(),
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildLoadingState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppTheme.primary.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Loading animation...',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.mutedForeground.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _getExerciseIcon(widget.exercise.muscleGroup),
          size: 64,
          color: AppTheme.primary.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 12),
        Text(
          widget.exercise.name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.mutedForeground.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            _gifLoadFailed && !ExerciseDBService().isConfigured
                ? 'Add API key for animations'
                : 'Animation not available',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.mutedForeground.withValues(alpha: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTag(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.secondary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.foreground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryMuscleTag(String muscle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        muscle,
        style: const TextStyle(
          fontSize: 12,
          color: AppTheme.accent,
        ),
      ),
    );
  }

  Widget _buildDefaultStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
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
      case 'arms':
        return Icons.sports_handball;
      case 'core':
        return Icons.self_improvement;
      default:
        return Icons.fitness_center;
    }
  }
}

// Show exercise detail
void showExerciseDetail(BuildContext context, Exercise exercise, {VoidCallback? onSwap}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => ExerciseDetailSheet(
        exercise: exercise,
        onSwap: onSwap,
      ),
    ),
  );
}
