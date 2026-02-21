import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/custom_workout.dart';
import '../providers/workout_provider.dart';
import '../providers/user_provider.dart';
import '../services/storage_service.dart';
import '../services/backup_service.dart';
import '../utils/constants.dart';
import 'custom_workout_screen.dart';
import 'onboarding/onboarding_screen.dart';
import 'main_navigation.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<WorkoutProvider, UserProvider>(
      builder: (context, workoutProvider, userProvider, child) {
        final stats = workoutProvider.userStats;
        final profile = userProvider.profile;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 16),
                _buildProfileHeader(profile.name, profile.experienceLevel),
                const SizedBox(height: 24),
                _buildStatsRow(stats),
                const SizedBox(height: 20),
                _buildCustomWorkoutsSection(context),
                const SizedBox(height: 20),
                _buildGoalsSection(stats),
                const SizedBox(height: 20),
                _buildQuickAchievements(workoutProvider),
                const SizedBox(height: 20),
                _buildSettingsSection(context),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(String name, String level) {
    String levelDisplay;
    switch (level) {
      case 'beginner':
        levelDisplay = 'Beginner';
        break;
      case 'advanced':
        levelDisplay = 'Advanced';
        break;
      default:
        levelDisplay = 'Intermediate';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primary.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.white,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.card, width: 3),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            name.isNotEmpty ? name : 'Fitness Warrior',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'FORGE Member',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: AppTheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  levelDisplay,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(dynamic stats) {
    return Row(
      children: [
        Expanded(child: _buildStatItem('${stats.totalWorkouts}', 'Workouts', Icons.fitness_center)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatItem('${stats.currentStreak}', 'Day Streak', Icons.local_fire_department)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatItem(_formatNumber(stats.totalCalories), 'Calories', Icons.whatshot)),
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return '$number';
  }

  Widget _buildStatItem(String value, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primary, size: 24),
          const SizedBox(height: 8),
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
              fontSize: 11,
              color: AppTheme.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomWorkoutsSection(BuildContext context) {
    return FutureBuilder<List<CustomWorkout>>(
      future: _loadCustomWorkouts(),
      builder: (context, snapshot) {
        final workouts = snapshot.data ?? [];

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
                  const Row(
                    children: [
                      Icon(Icons.playlist_add, color: AppTheme.accent, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'My Workouts',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.foreground,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _createCustomWorkout(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Create',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (workouts.isEmpty)
                Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.fitness_center,
                        size: 48,
                        color: AppTheme.mutedForeground.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No custom workouts yet',
                        style: TextStyle(
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Create your own workout routines',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...workouts.take(3).map((workout) => _buildCustomWorkoutItem(context, workout)),
              if (workouts.length > 3) ...[
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () {},
                    child: Text(
                      'View All (${workouts.length})',
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<List<CustomWorkout>> _loadCustomWorkouts() async {
    final storage = await StorageService.getInstance();
    return storage.loadCustomWorkouts();
  }

  Widget _buildCustomWorkoutItem(BuildContext context, CustomWorkout workout) {
    return GestureDetector(
      onTap: () => _editCustomWorkout(context, workout),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.secondary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.fitness_center, color: AppTheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.foreground,
                    ),
                  ),
                  Text(
                    '${workout.exercises.length} exercises • ${workout.totalSets} sets',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.mutedForeground),
          ],
        ),
      ),
    );
  }

  void _createCustomWorkout(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CustomWorkoutScreen()),
    );
  }

  void _editCustomWorkout(BuildContext context, CustomWorkout workout) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomWorkoutScreen(existingWorkout: workout),
      ),
    );
  }

  Widget _buildGoalsSection(dynamic stats) {
    const workoutsGoal = 5;
    const caloriesGoal = 2500;
    const minutesGoal = 200;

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
          const Row(
            children: [
              Icon(Icons.flag, color: AppTheme.primary, size: 24),
              SizedBox(width: 8),
              Text(
                'Weekly Goals',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildGoalProgress('Workouts', stats.workoutsThisWeek, workoutsGoal, AppTheme.primary),
          const SizedBox(height: 12),
          _buildGoalProgress('Calories', stats.caloriesThisWeek, caloriesGoal, AppTheme.destructive),
          const SizedBox(height: 12),
          _buildGoalProgress('Active Minutes', stats.minutesThisWeek, minutesGoal, AppTheme.accent),
        ],
      ),
    );
  }

  Widget _buildGoalProgress(String label, int current, int target, Color color) {
    final progress = current / target;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.foreground,
              ),
            ),
            Text(
              '$current / $target',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: AppTheme.secondary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAchievements(WorkoutProvider provider) {
    final achievements = provider.getUnlockedAchievements();
    final total = provider.achievements.length;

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
              const Row(
                children: [
                  Icon(Icons.emoji_events, color: AppTheme.primary, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Achievements',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.foreground,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${achievements.length}/$total',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? achievements.length / total : 0,
              minHeight: 8,
              backgroundColor: AppTheme.secondary,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
          const SizedBox(height: 16),
          // Recent achievements
          if (achievements.isEmpty)
            const Center(
              child: Text(
                'Complete workouts to earn achievements!',
                style: TextStyle(color: AppTheme.mutedForeground),
              ),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: achievements
                  .take(6)
                  .map((a) => _buildAchievementBadge(a.name, a.icon, true))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(String name, IconData icon, bool unlocked) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: unlocked
                ? AppTheme.primary.withValues(alpha: 0.1)
                : AppTheme.secondary,
            shape: BoxShape.circle,
            border: Border.all(
              color: unlocked ? AppTheme.primary : AppTheme.border,
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            color: unlocked ? AppTheme.primary : AppTheme.mutedForeground,
            size: 24,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 56,
          child: Text(
            name,
            style: TextStyle(
              fontSize: 9,
              color: unlocked ? AppTheme.foreground : AppTheme.mutedForeground,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          _buildSettingsItem(Icons.download_outlined, 'Export Data', onTap: () => _exportData(context)),
          _buildDivider(),
          _buildSettingsItem(Icons.upload_outlined, 'Import Data', onTap: () => _importData(context)),
          _buildDivider(),
          _buildSettingsItem(Icons.share_outlined, 'Share Backup', onTap: () => _shareBackup(context)),
          _buildDivider(),
          _buildSettingsItem(Icons.notifications_outlined, 'Notifications', onTap: () {}),
          _buildDivider(),
          _buildSettingsItem(Icons.help_outline, 'Help & Support', onTap: () {}),
          _buildDivider(),
          _buildSettingsItem(
            Icons.delete_outline,
            'Clear All Data',
            isDestructive: true,
            onTap: () => _clearData(context),
          ),
          _buildDivider(),
          _buildSettingsItem(
            Icons.restart_alt,
            'Reset to Onboarding (Test)',
            isDestructive: true,
            onTap: () => _resetToOnboarding(context),
          ),
        ],
      ),
    );
  }

  void _exportData(BuildContext context) async {
    try {
      final filePath = await BackupService.exportToFile();
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup saved to: $filePath')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to export data')),
        );
      }
    }
  }

  void _importData(BuildContext context) {
    // Show info dialog - in a real app, you'd use file_picker
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Import Data', style: TextStyle(color: AppTheme.foreground)),
        content: const Text(
          'To import data, locate your backup file (forge_backup_*.json) and paste its contents when prompted.',
          style: TextStyle(color: AppTheme.mutedForeground),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showImportDialog(context);
            },
            child: const Text('Continue', style: TextStyle(color: AppTheme.primary)),
          ),
        ],
      ),
    );
  }

  void _showImportDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Paste Backup JSON', style: TextStyle(color: AppTheme.foreground)),
        content: TextField(
          controller: controller,
          maxLines: 5,
          style: const TextStyle(color: AppTheme.foreground, fontSize: 12),
          decoration: InputDecoration(
            hintText: 'Paste backup JSON here...',
            hintStyle: const TextStyle(color: AppTheme.mutedForeground),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final success = await BackupService.restoreFromJson(controller.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success
                          ? 'Data imported successfully! Restart app to see changes.'
                          : 'Failed to import data. Invalid format.'),
                    ),
                  );
                }
              }
            },
            child: const Text('Import', style: TextStyle(color: AppTheme.primary)),
          ),
        ],
      ),
    );
  }

  void _shareBackup(BuildContext context) async {
    try {
      await BackupService.shareBackup();
      HapticFeedback.mediumImpact();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to share backup')),
        );
      }
    }
  }

  void _clearData(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear All Data?', style: TextStyle(color: AppTheme.foreground)),
        content: const Text(
          'This will permanently delete all your workout history, stats, and achievements. This action cannot be undone.',
          style: TextStyle(color: AppTheme.mutedForeground),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final storage = await StorageService.getInstance();
              await storage.clearAll();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All data cleared. Restart app to reset.')),
                );
              }
            },
            child: const Text('Clear', style: TextStyle(color: AppTheme.destructive)),
          ),
        ],
      ),
    );
  }

  void _resetToOnboarding(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Reset to Onboarding?', style: TextStyle(color: AppTheme.foreground)),
        content: const Text(
          'This will clear all data and take you back to the welcome screen. Use this for testing.',
          style: TextStyle(color: AppTheme.mutedForeground),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Clear all storage data
              final storage = await StorageService.getInstance();
              await storage.clearAll();

              // Clear user profile (resets onboarding)
              if (!context.mounted) return;
              final userProvider = context.read<UserProvider>();
              await userProvider.clearProfile();

              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);

              // Restart app by going to onboarding screen
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const _RestartApp()),
                (route) => false,
              );
            },
            child: const Text('Reset', style: TextStyle(color: AppTheme.destructive)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(
    IconData icon,
    String title, {
    String? subtitle,
    bool isDestructive = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDestructive
                    ? AppTheme.destructive.withValues(alpha: 0.1)
                    : AppTheme.secondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isDestructive ? AppTheme.destructive : AppTheme.foreground,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  color: isDestructive ? AppTheme.destructive : AppTheme.foreground,
                ),
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.mutedForeground,
                ),
              ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.mutedForeground,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      color: AppTheme.border,
      indent: 56,
    );
  }
}

// Helper widget to restart app and show onboarding
class _RestartApp extends StatelessWidget {
  const _RestartApp();

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        if (!userProvider.isOnboardingComplete) {
          return const OnboardingScreen();
        }
        return const MainNavigation();
      },
    );
  }
}
