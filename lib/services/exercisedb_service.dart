import 'package:shared_preferences/shared_preferences.dart';

class ExerciseDBService {
  static final ExerciseDBService _instance = ExerciseDBService._internal();
  factory ExerciseDBService() => _instance;
  ExerciseDBService._internal();

  final Map<String, String?> _imageCache = {};

  // Direct mapping of exercise names to working image URLs
  // Using MuscleWiki images which are reliable
  static const Map<String, String> _exerciseImages = {
    // Chest
    'bench press': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Bench-Press.gif',
    'push-ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Push-Up.gif',
    'push ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Push-Up.gif',
    'dumbbell flyes': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Fly.gif',
    'dumbbell fly': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Fly.gif',
    'incline bench press': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Incline-Barbell-Bench-Press.gif',
    'incline dumbbell press': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Incline-Dumbbell-Press.gif',
    'cable crossover': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Cable-Crossover.gif',
    'chest dips': 'https://fitnessprogramer.com/wp-content/uploads/2021/06/Chest-Dips.gif',
    'decline push-ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Decline-Push-Up.gif',
    'diamond push-ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Diamond-Push-up.gif',
    'wide push-ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Wide-Grip-Push-Up.gif',

    // Back
    'pull-ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Pull-up.gif',
    'pull ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Pull-up.gif',
    'lat pulldown': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Lat-Pulldown.gif',
    'barbell rows': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Bent-Over-Row.gif',
    'bent over rows': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Bent-Over-Row.gif',
    'dumbbell rows': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Row.gif',
    'seated cable row': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Seated-Cable-Row.gif',
    'deadlift': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Deadlift.gif',
    'chin-ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Chin-Up.gif',
    't-bar row': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/T-Bar-Row.gif',
    'face pulls': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Face-Pull.gif',
    'inverted rows': 'https://fitnessprogramer.com/wp-content/uploads/2021/06/Inverted-Row.gif',
    'superman': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Superman.gif',

    // Legs
    'squats': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Squat.gif',
    'barbell squats': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Squat.gif',
    'leg press': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Leg-Press.gif',
    'lunges': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Lunge.gif',
    'leg curls': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Leg-Curl.gif',
    'leg extensions': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Leg-Extension.gif',
    'calf raises': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Standing-Calf-Raise.gif',
    'romanian deadlift': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Romanian-Deadlift.gif',
    'goblet squats': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Goblet-Squat.gif',
    'bulgarian split squats': 'https://fitnessprogramer.com/wp-content/uploads/2021/05/Dumbbell-Bulgarian-Split-Squat.gif',
    'hip thrusts': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Hip-Thrust.gif',
    'glute bridges': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Glute-Bridge.gif',
    'wall sit': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Wall-Sit.gif',
    'bodyweight squats': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Bodyweight-Squat.gif',

    // Shoulders
    'overhead press': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Shoulder-Press.gif',
    'military press': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Shoulder-Press.gif',
    'lateral raises': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Lateral-Raise.gif',
    'front raises': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Front-Raise.gif',
    'rear delt flyes': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Rear-Delt-Fly.gif',
    'arnold press': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Arnold-Press.gif',
    'upright rows': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Upright-Row.gif',
    'shrugs': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Shrug.gif',
    'pike push-ups': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Pike-Push-up.gif',

    // Biceps
    'bicep curls': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Curl.gif',
    'barbell curls': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Curl.gif',
    'hammer curls': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Hammer-Curl.gif',
    'preacher curls': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Preacher-Curl.gif',
    'concentration curls': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Concentration-Curl.gif',
    'incline dumbbell curls': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Incline-Dumbbell-Curl.gif',

    // Triceps
    'tricep dips': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Triceps-Dip.gif',
    'tricep pushdowns': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Pushdown.gif',
    'skull crushers': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Skull-Crusher.gif',
    'overhead tricep extension': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Triceps-Extension.gif',
    'close grip bench press': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Close-Grip-Bench-Press.gif',
    'tricep kickbacks': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Kickback.gif',
    'bench dips': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Bench-Dip.gif',

    // Core
    'plank': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Plank.gif',
    'crunches': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Crunch.gif',
    'russian twists': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Russian-Twist.gif',
    'leg raises': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Lying-Leg-Raise.gif',
    'bicycle crunches': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Bicycle-Crunch.gif',
    'mountain climbers': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Mountain-Climber.gif',
    'dead bug': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dead-Bug.gif',
    'hanging leg raises': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Hanging-Leg-Raise.gif',
    'side plank': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Side-Plank.gif',

    // Warmup/Cardio
    'jumping jacks': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Jumping-Jack.gif',
    'high knees': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/High-Knee.gif',
    'burpees': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Burpee.gif',
    'arm circles': 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Arm-Circle.gif',
  };

  Future<String?> getExerciseGif(String exerciseName) async {
    final normalizedName = exerciseName.toLowerCase().trim();

    // Check direct mapping first
    if (_exerciseImages.containsKey(normalizedName)) {
      return _exerciseImages[normalizedName]!;
    }

    // Try partial matches
    for (final entry in _exerciseImages.entries) {
      if (normalizedName.contains(entry.key) || entry.key.contains(normalizedName)) {
        return entry.value;
      }
    }

    // Try word-based matching
    final words = normalizedName.split(' ').where((w) => w.length > 2).toList();
    for (final entry in _exerciseImages.entries) {
      int matchCount = 0;
      for (final word in words) {
        if (entry.key.contains(word)) matchCount++;
      }
      if (matchCount >= 2 || (words.length == 1 && matchCount == 1)) {
        return entry.value;
      }
    }

    return null;
  }

  Future<void> clearCache() async {
    _imageCache.clear();
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) =>
        k.startsWith('exercise_img_') || k.startsWith('exercise_gif_')).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  bool get isConfigured => true;
}
