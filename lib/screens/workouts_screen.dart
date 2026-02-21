import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';
import '../models/workout.dart';
import '../utils/constants.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildTabBar(),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildHistoryTab(),
              _buildSavedTab(),
              _buildTemplatesTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Workouts',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.foreground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your workout library',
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
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.add,
            color: AppTheme.background,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: AppTheme.background,
        unselectedLabelColor: AppTheme.mutedForeground,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'History'),
          Tab(text: 'Saved'),
          Tab(text: 'Templates'),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) {
        if (provider.workoutHistory.isEmpty) {
          return _buildEmptyState(
            icon: Icons.history,
            title: 'No workout history yet',
            subtitle: 'Complete your first workout to see it here',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.workoutHistory.length,
          itemBuilder: (context, index) {
            return _buildHistoryCard(provider.workoutHistory[index], provider);
          },
        );
      },
    );
  }

  Widget _buildHistoryCard(Workout workout, WorkoutProvider provider) {
    final totalSets = workout.exercises.fold<int>(0, (sum, e) => sum + e.sets);
    final formattedDate = _formatDate(workout.createdAt);
    final isSaved = provider.isWorkoutSaved(workout.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workout.targetMuscles.join(', '),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.foreground,
                        ),
                      ),
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (isSaved) {
                        provider.unsaveWorkout(workout.id);
                      } else {
                        provider.saveWorkout(workout);
                      }
                    },
                    child: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: isSaved ? AppTheme.primary : AppTheme.mutedForeground,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Completed',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildHistoryStat(Icons.timer, '${workout.estimatedDuration} min'),
              const SizedBox(width: 16),
              _buildHistoryStat(Icons.repeat, '$totalSets sets'),
              const SizedBox(width: 16),
              _buildHistoryStat(Icons.list, '${workout.exercises.length} exercises'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryStat(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.mutedForeground),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.mutedForeground,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildSavedTab() {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) {
        if (provider.savedWorkouts.isEmpty) {
          return _buildEmptyState(
            icon: Icons.bookmark_border,
            title: 'No saved workouts',
            subtitle: 'Tap the bookmark icon on any workout to save it here',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.savedWorkouts.length,
          itemBuilder: (context, index) {
            final workout = provider.savedWorkouts[index];
            return _buildSavedCard(workout, provider);
          },
        );
      },
    );
  }

  Widget _buildSavedCard(Workout workout, WorkoutProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primary.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.bookmark,
              color: AppTheme.background,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout.targetMuscles.join(', '),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _getIntensityLabel(workout.difficulty),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.primary,
                      ),
                    ),
                    Text(
                      ' • ${workout.estimatedDuration} min • ${workout.exercises.length} exercises',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              provider.unsaveWorkout(workout.id);
            },
            child: Icon(
              Icons.close,
              color: AppTheme.mutedForeground,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  String _getIntensityLabel(String difficulty) {
    switch (difficulty) {
      case 'low':
        return 'Light';
      case 'high':
        return 'Intense';
      default:
        return 'Medium';
    }
  }

  Widget _buildTemplatesTab() {
    final templates = [
      {
        'name': 'Push Day',
        'description': 'Chest, Shoulders, Triceps',
        'duration': 60,
        'icon': Icons.arrow_upward,
        'color': AppTheme.primary,
      },
      {
        'name': 'Pull Day',
        'description': 'Back, Biceps, Rear Delts',
        'duration': 60,
        'icon': Icons.arrow_downward,
        'color': AppTheme.accent,
      },
      {
        'name': 'Leg Day',
        'description': 'Quads, Hamstrings, Calves',
        'duration': 50,
        'icon': Icons.directions_run,
        'color': AppTheme.destructive,
      },
      {
        'name': 'Upper Body',
        'description': 'Full upper body workout',
        'duration': 45,
        'icon': Icons.accessibility_new,
        'color': Colors.purple,
      },
      {
        'name': 'Lower Body',
        'description': 'Full lower body workout',
        'duration': 45,
        'icon': Icons.directions_walk,
        'color': Colors.blue,
      },
      {
        'name': 'Full Body',
        'description': 'Complete body workout',
        'duration': 60,
        'icon': Icons.person,
        'color': Colors.teal,
      },
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.95,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: templates.length,
      itemBuilder: (context, index) {
        final template = templates[index];
        return _buildTemplateCard(template);
      },
    );
  }

  Widget _buildTemplateCard(Map<String, dynamic> template) {
    final color = template['color'] as Color;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              template['icon'] as IconData,
              color: color,
              size: 24,
            ),
          ),
          const Spacer(),
          Text(
            template['name'] as String,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            template['description'] as String,
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.mutedForeground,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.timer, size: 14, color: AppTheme.mutedForeground),
              const SizedBox(width: 4),
              Text(
                '${template['duration']} min',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.mutedForeground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.card,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 48,
                color: AppTheme.mutedForeground,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.foreground,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
