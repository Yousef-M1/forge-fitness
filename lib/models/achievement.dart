import 'package:flutter/material.dart';

enum AchievementCategory {
  workout,
  streak,
  strength,
  consistency,
  milestone,
}

class Achievement {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final AchievementCategory category;
  final int targetValue;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final int currentProgress;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.targetValue,
    this.isUnlocked = false,
    this.unlockedAt,
    this.currentProgress = 0,
  });

  Achievement copyWith({
    String? id,
    String? name,
    String? description,
    IconData? icon,
    AchievementCategory? category,
    int? targetValue,
    bool? isUnlocked,
    DateTime? unlockedAt,
    int? currentProgress,
  }) {
    return Achievement(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      targetValue: targetValue ?? this.targetValue,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      currentProgress: currentProgress ?? this.currentProgress,
    );
  }

  double get progressPercent =>
      targetValue > 0 ? (currentProgress / targetValue).clamp(0.0, 1.0) : 0.0;

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: IconData(json['iconCodePoint'] ?? Icons.emoji_events.codePoint,
          fontFamily: 'MaterialIcons'),
      category: AchievementCategory.values[json['category'] ?? 0],
      targetValue: json['targetValue'] ?? 0,
      isUnlocked: json['isUnlocked'] ?? false,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'])
          : null,
      currentProgress: json['currentProgress'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconCodePoint': icon.codePoint,
      'category': category.index,
      'targetValue': targetValue,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'currentProgress': currentProgress,
    };
  }
}

// Predefined achievements
class Achievements {
  static List<Achievement> getAll() {
    return [
      // Workout achievements
      const Achievement(
        id: 'first_workout',
        name: 'First Steps',
        description: 'Complete your first workout',
        icon: Icons.fitness_center,
        category: AchievementCategory.workout,
        targetValue: 1,
      ),
      const Achievement(
        id: 'workouts_10',
        name: 'Getting Started',
        description: 'Complete 10 workouts',
        icon: Icons.star,
        category: AchievementCategory.workout,
        targetValue: 10,
      ),
      const Achievement(
        id: 'workouts_25',
        name: 'Dedicated',
        description: 'Complete 25 workouts',
        icon: Icons.star_half,
        category: AchievementCategory.workout,
        targetValue: 25,
      ),
      const Achievement(
        id: 'workouts_50',
        name: 'Committed',
        description: 'Complete 50 workouts',
        icon: Icons.star_outline,
        category: AchievementCategory.workout,
        targetValue: 50,
      ),
      const Achievement(
        id: 'workouts_100',
        name: 'Century Club',
        description: 'Complete 100 workouts',
        icon: Icons.military_tech,
        category: AchievementCategory.workout,
        targetValue: 100,
      ),

      // Streak achievements
      const Achievement(
        id: 'streak_3',
        name: 'On Fire',
        description: 'Reach a 3-day streak',
        icon: Icons.local_fire_department,
        category: AchievementCategory.streak,
        targetValue: 3,
      ),
      const Achievement(
        id: 'streak_7',
        name: 'Week Warrior',
        description: 'Reach a 7-day streak',
        icon: Icons.whatshot,
        category: AchievementCategory.streak,
        targetValue: 7,
      ),
      const Achievement(
        id: 'streak_14',
        name: 'Two Week Titan',
        description: 'Reach a 14-day streak',
        icon: Icons.bolt,
        category: AchievementCategory.streak,
        targetValue: 14,
      ),
      const Achievement(
        id: 'streak_30',
        name: 'Monthly Master',
        description: 'Reach a 30-day streak',
        icon: Icons.emoji_events,
        category: AchievementCategory.streak,
        targetValue: 30,
      ),

      // Strength achievements (PRs)
      const Achievement(
        id: 'first_pr',
        name: 'Personal Best',
        description: 'Set your first personal record',
        icon: Icons.trending_up,
        category: AchievementCategory.strength,
        targetValue: 1,
      ),
      const Achievement(
        id: 'prs_5',
        name: 'Record Breaker',
        description: 'Set 5 personal records',
        icon: Icons.leaderboard,
        category: AchievementCategory.strength,
        targetValue: 5,
      ),
      const Achievement(
        id: 'prs_10',
        name: 'Strength Seeker',
        description: 'Set 10 personal records',
        icon: Icons.workspace_premium,
        category: AchievementCategory.strength,
        targetValue: 10,
      ),
      const Achievement(
        id: 'prs_25',
        name: 'Iron Will',
        description: 'Set 25 personal records',
        icon: Icons.diamond,
        category: AchievementCategory.strength,
        targetValue: 25,
      ),

      // Consistency achievements
      const Achievement(
        id: 'early_bird',
        name: 'Early Bird',
        description: 'Complete a workout before 8 AM',
        icon: Icons.wb_sunny,
        category: AchievementCategory.consistency,
        targetValue: 1,
      ),
      const Achievement(
        id: 'night_owl',
        name: 'Night Owl',
        description: 'Complete a workout after 9 PM',
        icon: Icons.nightlight,
        category: AchievementCategory.consistency,
        targetValue: 1,
      ),
      const Achievement(
        id: 'weekend_warrior',
        name: 'Weekend Warrior',
        description: 'Complete workouts on both Saturday and Sunday',
        icon: Icons.calendar_today,
        category: AchievementCategory.consistency,
        targetValue: 1,
      ),

      // Milestone achievements
      const Achievement(
        id: 'calories_1000',
        name: 'Calorie Crusher',
        description: 'Burn 1,000 total calories',
        icon: Icons.local_fire_department,
        category: AchievementCategory.milestone,
        targetValue: 1000,
      ),
      const Achievement(
        id: 'calories_10000',
        name: 'Inferno',
        description: 'Burn 10,000 total calories',
        icon: Icons.whatshot,
        category: AchievementCategory.milestone,
        targetValue: 10000,
      ),
      const Achievement(
        id: 'minutes_500',
        name: 'Time Invested',
        description: 'Spend 500 minutes working out',
        icon: Icons.timer,
        category: AchievementCategory.milestone,
        targetValue: 500,
      ),
      const Achievement(
        id: 'minutes_1000',
        name: 'Marathon Effort',
        description: 'Spend 1,000 minutes working out',
        icon: Icons.hourglass_full,
        category: AchievementCategory.milestone,
        targetValue: 1000,
      ),
    ];
  }
}
