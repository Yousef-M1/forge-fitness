import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'storage_service.dart';
import '../models/workout.dart';
import '../models/exercise_log.dart';
import '../models/body_stats.dart';
import '../models/achievement.dart';
import '../models/user_stats.dart';

class BackupService {
  static Future<Map<String, dynamic>> createBackup() async {
    final storage = await StorageService.getInstance();

    return {
      'version': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'workoutHistory': storage.loadWorkoutHistory().map((w) => w.toJson()).toList(),
      'savedWorkouts': storage.loadSavedWorkouts().map((w) => w.toJson()).toList(),
      'workoutLogs': storage.loadWorkoutLogs().map((l) => l.toJson()).toList(),
      'personalRecords': storage.loadPersonalRecords().map((k, v) => MapEntry(k, v.toJson())),
      'bodyStats': storage.loadBodyStats().map((s) => s.toJson()).toList(),
      'achievements': storage.loadAchievements().map((k, v) => MapEntry(k, v.toJson())),
      'userStats': storage.loadUserStats().toJson(),
    };
  }

  static Future<String> exportToFile() async {
    final backup = await createBackup();
    final jsonString = const JsonEncoder.withIndent('  ').convert(backup);

    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final file = File('${directory.path}/forge_backup_$timestamp.json');

    await file.writeAsString(jsonString);
    return file.path;
  }

  static Future<void> shareBackup() async {
    final filePath = await exportToFile();
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        subject: 'FORGE Workout Backup',
        text: 'My FORGE workout data backup',
      ),
    );
  }

  static Future<bool> restoreFromJson(String jsonString) async {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      // Validate backup format
      if (!data.containsKey('version')) {
        return false;
      }

      final storage = await StorageService.getInstance();

      // Restore workout history
      if (data['workoutHistory'] != null) {
        final workouts = (data['workoutHistory'] as List)
            .map((w) => Workout.fromJson(w as Map<String, dynamic>))
            .toList();
        await storage.saveWorkoutHistory(workouts);
      }

      // Restore saved workouts
      if (data['savedWorkouts'] != null) {
        final saved = (data['savedWorkouts'] as List)
            .map((w) => Workout.fromJson(w as Map<String, dynamic>))
            .toList();
        await storage.saveSavedWorkouts(saved);
      }

      // Restore workout logs
      if (data['workoutLogs'] != null) {
        final logs = (data['workoutLogs'] as List)
            .map((l) => WorkoutLog.fromJson(l as Map<String, dynamic>))
            .toList();
        await storage.saveWorkoutLogs(logs);
      }

      // Restore personal records
      if (data['personalRecords'] != null) {
        final records = (data['personalRecords'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, PersonalRecord.fromJson(v as Map<String, dynamic>)));
        await storage.savePersonalRecords(records);
      }

      // Restore body stats
      if (data['bodyStats'] != null) {
        final stats = (data['bodyStats'] as List)
            .map((s) => BodyStats.fromJson(s as Map<String, dynamic>))
            .toList();
        await storage.saveBodyStats(stats);
      }

      // Restore achievements
      if (data['achievements'] != null) {
        final achievements = (data['achievements'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, Achievement.fromJson(v as Map<String, dynamic>)));
        await storage.saveAchievements(achievements);
      }

      // Restore user stats
      if (data['userStats'] != null) {
        final userStats = UserStats.fromJson(data['userStats'] as Map<String, dynamic>);
        await storage.saveUserStats(userStats);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  static String getBackupSummary(Map<String, dynamic> data) {
    final workouts = (data['workoutHistory'] as List?)?.length ?? 0;
    final logs = (data['workoutLogs'] as List?)?.length ?? 0;
    final prs = (data['personalRecords'] as Map?)?.length ?? 0;
    final bodyStats = (data['bodyStats'] as List?)?.length ?? 0;

    return '''
Backup Summary:
• $workouts workouts in history
• $logs workout logs with weights
• $prs personal records
• $bodyStats body stat entries
''';
  }
}
