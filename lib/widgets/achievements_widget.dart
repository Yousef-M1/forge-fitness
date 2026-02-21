import 'package:flutter/material.dart';
import '../models/achievement.dart';
import '../utils/constants.dart';

class AchievementsWidget extends StatelessWidget {
  final List<Achievement> achievements;
  final VoidCallback? onViewAll;

  const AchievementsWidget({
    super.key,
    required this.achievements,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = achievements.where((a) => a.isUnlocked).toList();
    final locked = achievements.where((a) => !a.isUnlocked).toList();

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
              Row(
                children: [
                  const Icon(Icons.emoji_events, color: AppTheme.primary, size: 24),
                  const SizedBox(width: 8),
                  const Text(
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
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${unlocked.length}/${achievements.length}',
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
              value: achievements.isNotEmpty
                  ? unlocked.length / achievements.length
                  : 0,
              minHeight: 8,
              backgroundColor: AppTheme.secondary,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
          const SizedBox(height: 20),
          // Recent unlocked
          if (unlocked.isNotEmpty) ...[
            const Text(
              'Recently Unlocked',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.mutedForeground,
              ),
            ),
            const SizedBox(height: 12),
            ...unlocked.take(3).map((a) => _buildAchievementItem(a, true)),
          ],
          // Locked achievements (show next ones to unlock)
          if (locked.isNotEmpty) ...[
            if (unlocked.isNotEmpty) const SizedBox(height: 16),
            const Text(
              'Up Next',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.mutedForeground,
              ),
            ),
            const SizedBox(height: 12),
            ...locked.take(2).map((a) => _buildAchievementItem(a, false)),
          ],
          if (onViewAll != null) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onViewAll,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.secondary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'View All Achievements',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.foreground,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAchievementItem(Achievement achievement, bool isUnlocked) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: isUnlocked
                  ? LinearGradient(
                      colors: [
                        AppTheme.primary.withValues(alpha: 0.2),
                        AppTheme.accent.withValues(alpha: 0.1),
                      ],
                    )
                  : null,
              color: isUnlocked ? null : AppTheme.secondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              achievement.icon,
              color: isUnlocked ? AppTheme.primary : AppTheme.mutedForeground,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isUnlocked
                        ? AppTheme.foreground
                        : AppTheme.mutedForeground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  achievement.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedForeground.withValues(alpha: 0.8),
                  ),
                ),
                if (!isUnlocked) ...[
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: achievement.progressPercent,
                      minHeight: 4,
                      backgroundColor: AppTheme.secondary,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isUnlocked)
            const Icon(
              Icons.check_circle,
              color: AppTheme.accent,
              size: 24,
            )
          else
            Text(
              '${achievement.currentProgress}/${achievement.targetValue}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.mutedForeground,
              ),
            ),
        ],
      ),
    );
  }
}

// Full screen achievements dialog
class AchievementsDialog extends StatelessWidget {
  final List<Achievement> achievements;

  const AchievementsDialog({
    super.key,
    required this.achievements,
  });

  @override
  Widget build(BuildContext context) {
    final categories = AchievementCategory.values;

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
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.2),
                    AppTheme.accent.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: AppTheme.primary, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'All Achievements',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.foreground,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppTheme.foreground),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: categories.map((category) {
                    final categoryAchievements = achievements
                        .where((a) => a.category == category)
                        .toList();
                    if (categoryAchievements.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return _buildCategorySection(category, categoryAchievements);
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(
      AchievementCategory category, List<Achievement> achievements) {
    String categoryName;
    IconData categoryIcon;

    switch (category) {
      case AchievementCategory.workout:
        categoryName = 'Workouts';
        categoryIcon = Icons.fitness_center;
        break;
      case AchievementCategory.streak:
        categoryName = 'Streaks';
        categoryIcon = Icons.local_fire_department;
        break;
      case AchievementCategory.strength:
        categoryName = 'Strength';
        categoryIcon = Icons.trending_up;
        break;
      case AchievementCategory.consistency:
        categoryName = 'Consistency';
        categoryIcon = Icons.calendar_today;
        break;
      case AchievementCategory.milestone:
        categoryName = 'Milestones';
        categoryIcon = Icons.flag;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(categoryIcon, color: AppTheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              categoryName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.foreground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...achievements.map((a) => _buildAchievementTile(a)),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildAchievementTile(Achievement achievement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: achievement.isUnlocked
            ? AppTheme.primary.withValues(alpha: 0.1)
            : AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: achievement.isUnlocked ? AppTheme.primary : AppTheme.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: achievement.isUnlocked
                  ? AppTheme.primary.withValues(alpha: 0.2)
                  : AppTheme.secondary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              achievement.icon,
              color: achievement.isUnlocked
                  ? AppTheme.primary
                  : AppTheme.mutedForeground,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: achievement.isUnlocked
                        ? AppTheme.foreground
                        : AppTheme.mutedForeground,
                  ),
                ),
                Text(
                  achievement.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedForeground.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          if (achievement.isUnlocked)
            const Icon(Icons.check_circle, color: AppTheme.accent, size: 24)
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.secondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${(achievement.progressPercent * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.mutedForeground,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
