// Structured workout templates for Gym and Home
// Each workout has 4-6 exercises in proper order (compound first, isolation last)

class WorkoutTemplate {
  final String programId;
  final int dayNumber;
  final String dayName;
  final List<String> gymExercises; // Exercise IDs for gym
  final List<String> homeExercises; // Exercise IDs for home

  const WorkoutTemplate({
    required this.programId,
    required this.dayNumber,
    required this.dayName,
    required this.gymExercises,
    required this.homeExercises,
  });
}

class WorkoutTemplates {
  // ==================== PUSH/PULL/LEGS ====================

  static const pplPush = WorkoutTemplate(
    programId: 'ppl',
    dayNumber: 1,
    dayName: 'Push Day',
    gymExercises: [
      'chest_2',      // Bench Press
      'chest_11',     // Incline Dumbbell Press
      'shoulders_1',  // Overhead Press
      'chest_5',      // Cable Crossover
      'triceps_2',    // Tricep Pushdowns
    ],
    homeExercises: [
      'chest_1',      // Push-ups
      'chest_8',      // Decline Push-ups (upper chest)
      'shoulders_3',  // Pike Push-ups
      'chest_7',      // Diamond Push-ups
      'triceps_1',    // Tricep Dips
    ],
  );

  static const pplPull = WorkoutTemplate(
    programId: 'ppl',
    dayNumber: 2,
    dayName: 'Pull Day',
    gymExercises: [
      'back_2',       // Bent Over Rows
      'back_3',       // Lat Pulldown
      'back_5',       // Dumbbell Rows
      'biceps_1',     // Bicep Curls
      'biceps_2',     // Hammer Curls
    ],
    homeExercises: [
      'back_1',       // Pull-ups
      'back_6',       // Inverted Rows
      'back_4',       // Superman
      'biceps_3',     // Chin-ups
      'biceps_5',     // Doorway Curls
    ],
  );

  static const pplLegs = WorkoutTemplate(
    programId: 'ppl',
    dayNumber: 3,
    dayName: 'Leg Day',
    gymExercises: [
      'legs_4',       // Romanian Deadlift
      'legs_3',       // Leg Press
      'legs_5',       // Leg Curls
      'legs_6',       // Calf Raises
      'core_1',       // Plank
    ],
    homeExercises: [
      'legs_1',       // Squats
      'legs_2',       // Lunges
      'legs_11',      // Glute Bridges
      'legs_7',       // Bulgarian Split Squats
      'core_1',       // Plank
    ],
  );

  // ==================== UPPER/LOWER ====================

  static const upperLowerUpper = WorkoutTemplate(
    programId: 'upper_lower',
    dayNumber: 1,
    dayName: 'Upper Body',
    gymExercises: [
      'chest_2',      // Bench Press
      'back_2',       // Bent Over Rows
      'shoulders_1',  // Overhead Press
      'back_3',       // Lat Pulldown
      'biceps_1',     // Bicep Curls
      'triceps_2',    // Tricep Pushdowns
    ],
    homeExercises: [
      'chest_1',      // Push-ups
      'back_1',       // Pull-ups
      'shoulders_3',  // Pike Push-ups
      'back_6',       // Inverted Rows
      'chest_7',      // Diamond Push-ups
      'triceps_1',    // Tricep Dips
    ],
  );

  static const upperLowerLower = WorkoutTemplate(
    programId: 'upper_lower',
    dayNumber: 2,
    dayName: 'Lower Body',
    gymExercises: [
      'legs_4',       // Romanian Deadlift
      'legs_3',       // Leg Press
      'legs_5',       // Leg Curls
      'legs_6',       // Calf Raises
      'core_4',       // Leg Raises
    ],
    homeExercises: [
      'legs_1',       // Squats
      'legs_2',       // Lunges
      'legs_11',      // Glute Bridges
      'legs_7',       // Bulgarian Split Squats
      'core_1',       // Plank
    ],
  );

  // ==================== FULL BODY ====================

  static const fullBodyA = WorkoutTemplate(
    programId: 'full_body',
    dayNumber: 1,
    dayName: 'Full Body A',
    gymExercises: [
      'chest_2',      // Bench Press
      'back_2',       // Bent Over Rows
      'legs_3',       // Leg Press
      'shoulders_2',  // Lateral Raises
      'core_1',       // Plank
    ],
    homeExercises: [
      'chest_1',      // Push-ups
      'back_1',       // Pull-ups
      'legs_1',       // Squats
      'shoulders_3',  // Pike Push-ups
      'core_1',       // Plank
    ],
  );

  static const fullBodyB = WorkoutTemplate(
    programId: 'full_body',
    dayNumber: 2,
    dayName: 'Full Body B',
    gymExercises: [
      'chest_10',     // Dumbbell Bench Press
      'back_3',       // Lat Pulldown
      'legs_4',       // Romanian Deadlift
      'biceps_1',     // Bicep Curls
      'triceps_2',    // Tricep Pushdowns
    ],
    homeExercises: [
      'chest_6',      // Wide Push-ups
      'back_6',       // Inverted Rows
      'legs_2',       // Lunges
      'biceps_3',     // Chin-ups
      'triceps_1',    // Tricep Dips
    ],
  );

  static const fullBodyC = WorkoutTemplate(
    programId: 'full_body',
    dayNumber: 3,
    dayName: 'Full Body C',
    gymExercises: [
      'shoulders_1',  // Overhead Press
      'back_5',       // Dumbbell Rows
      'legs_3',       // Leg Press
      'chest_3',      // Dumbbell Flyes
      'core_4',       // Leg Raises
    ],
    homeExercises: [
      'shoulders_3',  // Pike Push-ups
      'back_4',       // Superman
      'legs_7',       // Bulgarian Split Squats
      'chest_8',      // Decline Push-ups
      'core_3',       // Russian Twists
    ],
  );

  // ==================== BRO SPLIT ====================

  static const broChest = WorkoutTemplate(
    programId: 'bro_split',
    dayNumber: 1,
    dayName: 'Chest Day',
    gymExercises: [
      'chest_2',      // Bench Press
      'chest_11',     // Incline Dumbbell Press
      'chest_3',      // Dumbbell Flyes
      'chest_5',      // Cable Crossover
    ],
    homeExercises: [
      'chest_1',      // Push-ups
      'chest_8',      // Decline Push-ups
      'chest_6',      // Wide Push-ups
      'chest_7',      // Diamond Push-ups
    ],
  );

  static const broBack = WorkoutTemplate(
    programId: 'bro_split',
    dayNumber: 2,
    dayName: 'Back Day',
    gymExercises: [
      'back_2',       // Bent Over Rows
      'back_3',       // Lat Pulldown
      'back_5',       // Dumbbell Rows
      'back_4',       // Superman (for lower back)
    ],
    homeExercises: [
      'back_1',       // Pull-ups
      'back_6',       // Inverted Rows
      'back_4',       // Superman
      'back_7',       // Reverse Snow Angels
    ],
  );

  static const broShoulders = WorkoutTemplate(
    programId: 'bro_split',
    dayNumber: 3,
    dayName: 'Shoulder Day',
    gymExercises: [
      'shoulders_1',  // Overhead Press
      'shoulders_2',  // Lateral Raises
      'shoulders_4',  // Front Raises
      'shoulders_5',  // Face Pulls
    ],
    homeExercises: [
      'shoulders_3',  // Pike Push-ups
      'shoulders_6',  // Elevated Pike Push-ups
      'shoulders_9',  // Prone I-Y-T Raises
      'shoulders_8',  // Plank to Downward Dog
    ],
  );

  static const broLegs = WorkoutTemplate(
    programId: 'bro_split',
    dayNumber: 4,
    dayName: 'Leg Day',
    gymExercises: [
      'legs_4',       // Romanian Deadlift
      'legs_3',       // Leg Press
      'legs_5',       // Leg Curls
      'legs_6',       // Calf Raises
    ],
    homeExercises: [
      'legs_1',       // Squats
      'legs_2',       // Lunges
      'legs_11',      // Glute Bridges
      'legs_7',       // Bulgarian Split Squats
    ],
  );

  static const broArms = WorkoutTemplate(
    programId: 'bro_split',
    dayNumber: 5,
    dayName: 'Arm Day',
    gymExercises: [
      'biceps_1',     // Bicep Curls
      'triceps_2',    // Tricep Pushdowns
      'biceps_2',     // Hammer Curls
      'triceps_4',    // Overhead Tricep Extension
    ],
    homeExercises: [
      'biceps_3',     // Chin-ups
      'triceps_1',    // Tricep Dips
      'biceps_5',     // Doorway Curls
      'triceps_3',    // Close-Grip Push-ups
    ],
  );

  // ==================== STRENGTH BUILDER ====================

  static const strengthSquat = WorkoutTemplate(
    programId: 'strength',
    dayNumber: 1,
    dayName: 'Squat Focus',
    gymExercises: [
      'legs_3',       // Leg Press (as squat substitute)
      'legs_4',       // Romanian Deadlift
      'legs_5',       // Leg Curls
      'core_1',       // Plank
    ],
    homeExercises: [
      'legs_9',       // Pistol Squats
      'legs_1',       // Squats
      'legs_11',      // Glute Bridges
      'core_1',       // Plank
    ],
  );

  static const strengthBench = WorkoutTemplate(
    programId: 'strength',
    dayNumber: 2,
    dayName: 'Bench Focus',
    gymExercises: [
      'chest_2',      // Bench Press
      'chest_10',     // Dumbbell Bench Press
      'triceps_2',    // Tricep Pushdowns
      'shoulders_2',  // Lateral Raises
    ],
    homeExercises: [
      'chest_1',      // Push-ups
      'chest_9',      // Archer Push-ups
      'triceps_1',    // Tricep Dips
      'shoulders_3',  // Pike Push-ups
    ],
  );

  static const strengthDeadlift = WorkoutTemplate(
    programId: 'strength',
    dayNumber: 3,
    dayName: 'Deadlift Focus',
    gymExercises: [
      'legs_4',       // Romanian Deadlift
      'back_2',       // Bent Over Rows
      'back_5',       // Dumbbell Rows
      'core_4',       // Leg Raises
    ],
    homeExercises: [
      'legs_12',      // Single Leg Deadlift
      'back_1',       // Pull-ups
      'back_6',       // Inverted Rows
      'core_4',       // Leg Raises
    ],
  );

  static const strengthPress = WorkoutTemplate(
    programId: 'strength',
    dayNumber: 4,
    dayName: 'Press Focus',
    gymExercises: [
      'shoulders_1',  // Overhead Press
      'chest_11',     // Incline Dumbbell Press
      'triceps_4',    // Overhead Tricep Extension
      'shoulders_5',  // Face Pulls
    ],
    homeExercises: [
      'shoulders_6',  // Elevated Pike Push-ups
      'chest_8',      // Decline Push-ups
      'triceps_3',    // Close-Grip Push-ups
      'shoulders_10', // Hindu Push-ups
    ],
  );

  // Get template for a specific program and day
  static WorkoutTemplate? getTemplate(String programId, int dayNumber) {
    final templates = _allTemplates.where(
      (t) => t.programId == programId && t.dayNumber == dayNumber
    );
    if (templates.isEmpty) {
      // For PPL days 4-6, use the same as days 1-3
      if (programId == 'ppl' && dayNumber > 3) {
        return getTemplate(programId, dayNumber - 3);
      }
      // For Upper/Lower days 3-4, use the same as days 1-2
      if (programId == 'upper_lower' && dayNumber > 2) {
        return getTemplate(programId, dayNumber - 2);
      }
      return null;
    }
    return templates.first;
  }

  static const List<WorkoutTemplate> _allTemplates = [
    // PPL
    pplPush, pplPull, pplLegs,
    // Upper/Lower
    upperLowerUpper, upperLowerLower,
    // Full Body
    fullBodyA, fullBodyB, fullBodyC,
    // Bro Split
    broChest, broBack, broShoulders, broLegs, broArms,
    // Strength
    strengthSquat, strengthBench, strengthDeadlift, strengthPress,
  ];

  // ==================== QUICK WORKOUTS (Single Muscle) ====================

  static const quickChest = WorkoutTemplate(
    programId: 'quick',
    dayNumber: 1,
    dayName: 'Chest Workout',
    gymExercises: [
      'chest_2',      // Bench Press
      'chest_11',     // Incline Dumbbell Press
      'chest_3',      // Dumbbell Flyes
      'chest_5',      // Cable Crossover
    ],
    homeExercises: [
      'chest_1',      // Push-ups
      'chest_8',      // Decline Push-ups
      'chest_6',      // Wide Push-ups
      'chest_7',      // Diamond Push-ups
    ],
  );

  static const quickBack = WorkoutTemplate(
    programId: 'quick',
    dayNumber: 2,
    dayName: 'Back Workout',
    gymExercises: [
      'back_2',       // Bent Over Rows
      'back_3',       // Lat Pulldown
      'back_5',       // Dumbbell Rows
      'back_4',       // Superman
    ],
    homeExercises: [
      'back_1',       // Pull-ups
      'back_6',       // Inverted Rows
      'back_4',       // Superman
      'back_7',       // Reverse Snow Angels
    ],
  );

  static const quickLegs = WorkoutTemplate(
    programId: 'quick',
    dayNumber: 3,
    dayName: 'Leg Workout',
    gymExercises: [
      'legs_4',       // Romanian Deadlift
      'legs_3',       // Leg Press
      'legs_5',       // Leg Curls
      'legs_6',       // Calf Raises
    ],
    homeExercises: [
      'legs_1',       // Squats
      'legs_2',       // Lunges
      'legs_11',      // Glute Bridges
      'legs_7',       // Bulgarian Split Squats
    ],
  );

  static const quickShoulders = WorkoutTemplate(
    programId: 'quick',
    dayNumber: 4,
    dayName: 'Shoulder Workout',
    gymExercises: [
      'shoulders_1',  // Overhead Press
      'shoulders_2',  // Lateral Raises
      'shoulders_4',  // Front Raises
      'shoulders_5',  // Face Pulls
    ],
    homeExercises: [
      'shoulders_3',  // Pike Push-ups
      'shoulders_6',  // Elevated Pike Push-ups
      'shoulders_9',  // Prone I-Y-T Raises
      'shoulders_10', // Hindu Push-ups
    ],
  );

  static const quickArms = WorkoutTemplate(
    programId: 'quick',
    dayNumber: 5,
    dayName: 'Arm Workout',
    gymExercises: [
      'biceps_1',     // Bicep Curls
      'triceps_2',    // Tricep Pushdowns
      'biceps_2',     // Hammer Curls
      'triceps_4',    // Overhead Tricep Extension
    ],
    homeExercises: [
      'biceps_3',     // Chin-ups
      'triceps_1',    // Tricep Dips
      'biceps_5',     // Doorway Curls
      'triceps_3',    // Close-Grip Push-ups
    ],
  );

  static const quickCore = WorkoutTemplate(
    programId: 'quick',
    dayNumber: 6,
    dayName: 'Core Workout',
    gymExercises: [
      'core_1',       // Plank
      'core_4',       // Leg Raises
      'core_7',       // Cable Woodchops
      'core_3',       // Russian Twists
    ],
    homeExercises: [
      'core_1',       // Plank
      'core_4',       // Leg Raises
      'core_5',       // Mountain Climbers
      'core_3',       // Russian Twists
    ],
  );

  // Get quick workout template by muscle group
  static WorkoutTemplate? getQuickWorkout(String muscleGroup) {
    switch (muscleGroup.toLowerCase()) {
      case 'chest':
        return quickChest;
      case 'back':
        return quickBack;
      case 'legs':
        return quickLegs;
      case 'shoulders':
        return quickShoulders;
      case 'arms':
        return quickArms;
      case 'core':
        return quickCore;
      default:
        return null;
    }
  }
}
