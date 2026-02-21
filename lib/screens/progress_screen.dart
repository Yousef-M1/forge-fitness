import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';
import '../utils/constants.dart';
import '../widgets/body_stats_widget.dart';
import '../widgets/achievements_widget.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String? _selectedExerciseId;

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) {
        final loggedExercises = provider.getLoggedExercises();

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _buildHeader(),
                const SizedBox(height: 24),

                // Body Stats Section
                const BodyStatsWidget(),
                const SizedBox(height: 20),

                // Exercise Progress Section
                _buildExerciseProgressSection(provider, loggedExercises),
                const SizedBox(height: 20),

                // Achievements Section
                AchievementsWidget(
                  achievements: provider.getAllAchievements(),
                  onViewAll: () => _showAllAchievements(context, provider),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Progress',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.foreground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Track your fitness journey',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.mutedForeground,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: const Icon(
            Icons.show_chart,
            color: AppTheme.primary,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseProgressSection(
      WorkoutProvider provider, List<Map<String, String>> exercises) {
    return Container(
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
              const Icon(Icons.trending_up, color: AppTheme.primary, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Exercise Progress',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (exercises.isEmpty) ...[
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 48,
                    color: AppTheme.mutedForeground.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No exercise data yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Complete workouts with weights to track progress',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedForeground,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ] else ...[
            // Exercise selector dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButton<String>(
                value: _selectedExerciseId ?? exercises.first['id'],
                isExpanded: true,
                dropdownColor: AppTheme.card,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down, color: AppTheme.foreground),
                items: exercises.map((exercise) {
                  return DropdownMenuItem<String>(
                    value: exercise['id'],
                    child: Text(
                      exercise['name']!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.foreground,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedExerciseId = value;
                  });
                },
              ),
            ),
            const SizedBox(height: 20),
            // Chart
            _buildExerciseChart(provider),
          ],
        ],
      ),
    );
  }

  Widget _buildExerciseChart(WorkoutProvider provider) {
    final exercises = provider.getLoggedExercises();
    if (exercises.isEmpty) return const SizedBox.shrink();

    final exerciseId = _selectedExerciseId ?? exercises.first['id']!;
    final progressData = provider.getExerciseProgress(exerciseId, days: 60);

    if (progressData.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.secondary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'Not enough data for this exercise',
            style: TextStyle(
              color: AppTheme.mutedForeground,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stats row
        Row(
          children: [
            _buildProgressStat(
              'Current',
              '${progressData.last['weight']} kg',
              Icons.fitness_center,
            ),
            const SizedBox(width: 12),
            _buildProgressStat(
              'Best',
              '${progressData.map((d) => d['weight'] as num).reduce((a, b) => a > b ? a : b)} kg',
              Icons.emoji_events,
            ),
            const SizedBox(width: 12),
            _buildProgressStat(
              'Sessions',
              '${progressData.length}',
              Icons.calendar_today,
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Mini chart
        SizedBox(
          height: 150,
          child: _buildMiniProgressChart(progressData),
        ),
      ],
    );
  }

  Widget _buildProgressStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.secondary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primary, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.foreground,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniProgressChart(List<Map<String, dynamic>> data) {
    return CustomPaint(
      painter: _ProgressChartPainter(data),
      size: const Size(double.infinity, 150),
    );
  }

  void _showAllAchievements(BuildContext context, WorkoutProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AchievementsDialog(
        achievements: provider.getAllAchievements(),
      ),
    );
  }
}

class _ProgressChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;

  _ProgressChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = AppTheme.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.primary.withValues(alpha: 0.3),
          AppTheme.primary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = AppTheme.border
      ..strokeWidth = 1;

    final weights = data.map((d) => (d['weight'] as num).toDouble()).toList();
    final minWeight = weights.reduce((a, b) => a < b ? a : b) * 0.95;
    final maxWeight = weights.reduce((a, b) => a > b ? a : b) * 1.05;
    final range = maxWeight - minWeight;

    // Draw horizontal grid lines
    for (int i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw chart
    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = data.length > 1
          ? (i / (data.length - 1)) * size.width
          : size.width / 2;
      final y = size.height - ((weights[i] - minWeight) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw dots
    final dotPaint = Paint()
      ..color = AppTheme.primary
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = AppTheme.card
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < data.length; i++) {
      final x = data.length > 1
          ? (i / (data.length - 1)) * size.width
          : size.width / 2;
      final y = size.height - ((weights[i] - minWeight) / range) * size.height;
      canvas.drawCircle(Offset(x, y), 5, dotPaint);
      canvas.drawCircle(Offset(x, y), 5, dotBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
