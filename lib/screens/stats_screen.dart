import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/exercise_log.dart';
import '../providers/workout_provider.dart';
import '../utils/constants.dart';
import '../widgets/body_stats_widget.dart';
import '../widgets/achievements_widget.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) {
        final stats = provider.userStats;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _buildHeader(),
                const SizedBox(height: 24),
                _buildWeeklyOverview(stats, provider),
                const SizedBox(height: 20),
                _buildStatsCards(stats),
                const SizedBox(height: 20),
                _buildWeeklyChart(stats),
                const SizedBox(height: 20),
                _buildStreakCalendar(stats),
                const SizedBox(height: 20),
                _buildPersonalRecords(stats),
                const SizedBox(height: 20),
                _buildExercisePRs(provider),
                const SizedBox(height: 20),
                // Body Stats
                const BodyStatsWidget(),
                const SizedBox(height: 20),
                // Achievements
                AchievementsWidget(
                  achievements: provider.getAllAchievements(),
                  onViewAll: () => _showAchievementsDialog(context, provider),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAchievementsDialog(BuildContext context, WorkoutProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AchievementsDialog(
        achievements: provider.getAllAchievements(),
      ),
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
              'Your Stats',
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
          child: Icon(
            Icons.calendar_month,
            color: AppTheme.primary,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyOverview(dynamic stats, WorkoutProvider provider) {
    // Calculate this week's stats
    final workoutsThisWeek = stats.workoutsThisWeek;
    final caloriesThisWeek = stats.caloriesThisWeek;
    final minutesThisWeek = provider.workoutHistory
        .where((w) {
          final now = DateTime.now();
          final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
          final startDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
          return w.createdAt.isAfter(startDate.subtract(const Duration(days: 1)));
        })
        .fold<int>(0, (sum, w) => sum + w.estimatedDuration);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withValues(alpha: 0.2),
            AppTheme.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_fire_department, color: AppTheme.primary, size: 24),
              const SizedBox(width: 8),
              Text(
                'This Week',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildWeeklyStatItem('Workouts', '$workoutsThisWeek', Icons.fitness_center),
              _buildWeeklyStatItem('Calories', _formatNumber(caloriesThisWeek), Icons.whatshot),
              _buildWeeklyStatItem('Minutes', '$minutesThisWeek', Icons.timer),
            ],
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return '$number';
  }

  Widget _buildWeeklyStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.foreground,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.mutedForeground,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards(dynamic stats) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Workouts',
            '${stats.totalWorkouts}',
            Icons.fitness_center,
            AppTheme.accent,
            stats.workoutsThisWeek > 0 ? '+${stats.workoutsThisWeek} this week' : 'Start today!',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Day Streak',
            '${stats.currentStreak}',
            Icons.local_fire_department,
            AppTheme.primary,
            stats.currentStreak > 0 ? 'Keep it up!' : 'Start streak!',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(dynamic stats) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

    // Get workout counts for each day this week
    final workoutValues = (stats.weeklyWorkouts as Map<String, int>).values.toList();
    final maxWorkouts = workoutValues.isEmpty
        ? 1
        : workoutValues.reduce((int a, int b) => a > b ? a : b);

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'This Week',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final isToday = index == DateTime.now().weekday - 1;
                final count = stats.weeklyWorkouts[dayKeys[index]] ?? 0;
                final heightRatio = maxWorkouts > 0 ? count / maxWorkouts : 0.0;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 32,
                      height: (80 * heightRatio).clamp(4.0, 80.0).toDouble(),
                      decoration: BoxDecoration(
                        color: isToday
                            ? AppTheme.primary
                            : count > 0
                                ? AppTheme.primary.withValues(alpha: 0.5)
                                : AppTheme.secondary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      days[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                        color: isToday ? AppTheme.primary : AppTheme.mutedForeground,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCalendar(dynamic stats) {
    // Get workout dates as DateTime objects
    final workoutDateTimes = stats.workoutDates
        .map<DateTime>((s) => DateTime.parse(s))
        .toSet();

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Streak Calendar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
              Row(
                children: [
                  Icon(Icons.local_fire_department, color: AppTheme.primary, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '${stats.currentStreak} days',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCalendarGrid(workoutDateTimes),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(Set<DateTime> workoutDates) {
    final today = DateTime.now();
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final firstDayOfMonth = DateTime(today.year, today.month, 1);
    final startingWeekday = firstDayOfMonth.weekday;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
              .map((d) => SizedBox(
                    width: 36,
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.mutedForeground,
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        Wrap(
          children: List.generate(42, (index) {
            final dayOffset = index - (startingWeekday - 1);
            if (dayOffset < 0 || dayOffset >= daysInMonth) {
              return const SizedBox(width: 36, height: 36);
            }
            final day = dayOffset + 1;
            final date = DateTime(today.year, today.month, day);
            final isWorkoutDay = workoutDates.any((d) =>
                d.year == date.year && d.month == date.month && d.day == date.day);
            final isToday = day == today.day;

            return Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: isWorkoutDay
                    ? AppTheme.primary.withValues(alpha: isToday ? 1.0 : 0.3)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: isToday && !isWorkoutDay
                    ? Border.all(color: AppTheme.primary, width: 2)
                    : null,
              ),
              child: Center(
                child: Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    color: isWorkoutDay
                        ? (isToday ? AppTheme.background : AppTheme.foreground)
                        : AppTheme.mutedForeground,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildPersonalRecords(dynamic stats) {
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
              Icon(Icons.emoji_events, color: AppTheme.primary, size: 24),
              const SizedBox(width: 8),
              Text(
                'Personal Records',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRecordItem('Longest Streak', '${stats.longestStreak} days', Icons.local_fire_department),
          _buildRecordItem('Most Calories (Day)', '${stats.mostCaloriesInDay} cal', Icons.whatshot),
          _buildRecordItem('Longest Workout', '${stats.longestWorkoutMinutes} min', Icons.timer),
          _buildRecordItem('Total Workouts', '${stats.totalWorkouts}', Icons.fitness_center),
        ],
      ),
    );
  }

  Widget _buildRecordItem(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.secondary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.mutedForeground,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExercisePRs(WorkoutProvider provider) {
    final prs = provider.getRecentPRs();

    if (prs.isEmpty) {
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
                Icon(Icons.fitness_center, color: AppTheme.accent, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Weight PRs',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 48,
                    color: AppTheme.mutedForeground.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No PRs yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Complete workouts with weights to track your PRs',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedForeground.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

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
              Icon(Icons.fitness_center, color: AppTheme.accent, size: 24),
              const SizedBox(width: 8),
              Text(
                'Weight PRs',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...prs.map((pr) => _buildPRItem(pr)),
        ],
      ),
    );
  }

  Widget _buildPRItem(PersonalRecord pr) {
    final daysSince = DateTime.now().difference(pr.achievedAt).inDays;
    String timeAgo;
    if (daysSince == 0) {
      timeAgo = 'Today';
    } else if (daysSince == 1) {
      timeAgo = 'Yesterday';
    } else if (daysSince < 7) {
      timeAgo = '$daysSince days ago';
    } else {
      timeAgo = '${(daysSince / 7).floor()} weeks ago';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.accent.withValues(alpha: 0.2),
                  AppTheme.primary.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.emoji_events,
              color: AppTheme.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pr.exerciseName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.foreground,
                  ),
                ),
                Text(
                  timeAgo,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${pr.weight}kg x ${pr.reps}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
