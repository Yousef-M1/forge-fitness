import '../models/exercise.dart';

class ExerciseDatabase {
  static final List<Exercise> exercises = [
    // CHEST
    Exercise(
      id: 'chest_1',
      name: 'Push-ups',
      muscleGroup: 'Chest',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Start in a plank position with hands shoulder-width apart. Lower your body until your chest nearly touches the floor. Push back up to starting position.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'chest_2',
      name: 'Bench Press',
      muscleGroup: 'Chest',
      equipment: 'Barbell',
      difficulty: 'Intermediate',
      instructions:
          'Lie on a bench with feet flat on the floor. Grip the barbell slightly wider than shoulder-width. Lower the bar to your chest, then press it back up.',
      defaultSets: 4,
      defaultReps: 10,
    ),
    Exercise(
      id: 'chest_3',
      name: 'Dumbbell Flyes',
      muscleGroup: 'Chest',
      equipment: 'Dumbbells',
      difficulty: 'Intermediate',
      instructions:
          'Lie on a bench holding dumbbells above your chest. With a slight bend in your elbows, lower the weights out to the sides. Bring them back together above your chest.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'chest_4',
      name: 'Incline Push-ups',
      muscleGroup: 'Chest',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Place hands on an elevated surface like a bench. Perform a push-up movement, lowering your chest to the surface.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'chest_5',
      name: 'Cable Crossover',
      muscleGroup: 'Chest',
      equipment: 'Cable Machine',
      difficulty: 'Intermediate',
      instructions:
          'Stand between cable machines with handles at shoulder height. Step forward and bring handles together in front of your chest in a hugging motion.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'chest_6',
      name: 'Wide Push-ups',
      muscleGroup: 'Chest',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Perform push-ups with hands placed wider than shoulder-width apart. This targets the outer chest more.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'chest_7',
      name: 'Diamond Push-ups',
      muscleGroup: 'Chest',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Place hands close together forming a diamond shape with thumbs and index fingers. Perform push-ups targeting inner chest.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'chest_8',
      name: 'Decline Push-ups',
      muscleGroup: 'Chest',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Place feet on an elevated surface with hands on the ground. Perform push-ups to target upper chest.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'chest_9',
      name: 'Archer Push-ups',
      muscleGroup: 'Chest',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Start in a wide push-up position. Lower your body toward one hand while keeping the other arm straight. Alternate sides.',
      defaultSets: 3,
      defaultReps: 8,
    ),
    Exercise(
      id: 'chest_10',
      name: 'Dumbbell Bench Press',
      muscleGroup: 'Chest',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Lie on a bench holding dumbbells at chest level. Press them up until arms are extended, then lower with control.',
      defaultSets: 4,
      defaultReps: 10,
    ),
    Exercise(
      id: 'chest_11',
      name: 'Incline Dumbbell Press',
      muscleGroup: 'Chest',
      equipment: 'Dumbbells',
      difficulty: 'Intermediate',
      instructions:
          'Lie on an incline bench holding dumbbells. Press up to target upper chest. Lower with control.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'chest_12',
      name: 'Explosive Push-ups',
      muscleGroup: 'Chest',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Perform a push-up explosively so your hands leave the ground at the top. Land softly and repeat.',
      defaultSets: 3,
      defaultReps: 8,
    ),
    Exercise(
      id: 'chest_13',
      name: 'Chest Dips',
      muscleGroup: 'Chest',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'On parallel bars, lean forward slightly. Lower your body by bending elbows until you feel a stretch in your chest. Push back up.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'chest_14',
      name: 'Svend Press',
      muscleGroup: 'Chest',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Hold a dumbbell or plate between your palms at chest level. Press forward while squeezing the weight, then bring back.',
      defaultSets: 3,
      defaultReps: 15,
    ),

    // BACK
    Exercise(
      id: 'back_1',
      name: 'Pull-ups',
      muscleGroup: 'Back',
      equipment: 'Pull-up Bar',
      difficulty: 'Intermediate',
      instructions:
          'Hang from a bar with palms facing away. Pull yourself up until your chin is above the bar. Lower yourself back down with control.',
      defaultSets: 3,
      defaultReps: 8,
    ),
    Exercise(
      id: 'back_2',
      name: 'Bent Over Rows',
      muscleGroup: 'Back',
      equipment: 'Barbell',
      difficulty: 'Intermediate',
      instructions:
          'Bend at the hips with knees slightly bent. Hold a barbell with arms extended. Pull the bar to your lower chest, squeezing shoulder blades together.',
      defaultSets: 4,
      defaultReps: 10,
    ),
    Exercise(
      id: 'back_3',
      name: 'Lat Pulldown',
      muscleGroup: 'Back',
      equipment: 'Cable Machine',
      difficulty: 'Beginner',
      instructions:
          'Sit at a lat pulldown machine. Grip the bar wider than shoulder-width. Pull the bar down to your upper chest, then slowly return to starting position.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'back_4',
      name: 'Superman',
      muscleGroup: 'Back',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lie face down with arms extended. Lift your arms, chest, and legs off the ground simultaneously. Hold briefly, then lower back down.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'back_5',
      name: 'Dumbbell Rows',
      muscleGroup: 'Back',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Place one knee and hand on a bench. Hold a dumbbell in the other hand. Pull the weight to your hip, then lower with control.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'back_6',
      name: 'Inverted Rows',
      muscleGroup: 'Back',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lie under a sturdy table or bar at waist height. Grip the edge and pull your chest up to meet it. Lower with control. Keep body straight.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'back_7',
      name: 'Reverse Snow Angels',
      muscleGroup: 'Back',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lie face down with arms at sides. Lift arms and chest slightly, then sweep arms overhead like making a snow angel. Return to start.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'back_8',
      name: 'Prone Y Raises',
      muscleGroup: 'Back',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lie face down with arms extended overhead in a Y position. Lift arms and chest off the ground, squeezing shoulder blades. Lower with control.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'back_9',
      name: 'Door Frame Rows',
      muscleGroup: 'Back',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand in a doorway, grip both sides of the frame. Lean back with arms extended, then pull yourself forward. Keep core tight.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'back_10',
      name: 'Towel Rows',
      muscleGroup: 'Back',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Loop a towel around a sturdy post or door handle. Grip both ends and lean back. Pull yourself up by squeezing shoulder blades together.',
      defaultSets: 3,
      defaultReps: 12,
    ),

    // SHOULDERS
    Exercise(
      id: 'shoulders_1',
      name: 'Overhead Press',
      muscleGroup: 'Shoulders',
      equipment: 'Barbell',
      difficulty: 'Intermediate',
      instructions:
          'Stand with feet shoulder-width apart, holding a barbell at shoulder height. Press the bar overhead until arms are fully extended. Lower back to shoulders.',
      defaultSets: 4,
      defaultReps: 8,
    ),
    Exercise(
      id: 'shoulders_2',
      name: 'Lateral Raises',
      muscleGroup: 'Shoulders',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Stand holding dumbbells at your sides. Raise arms out to the sides until parallel with the floor. Lower with control.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'shoulders_3',
      name: 'Pike Push-ups',
      muscleGroup: 'Shoulders',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Start in a pike position with hips high and hands on the floor. Lower your head toward the ground by bending elbows. Push back up.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'shoulders_4',
      name: 'Front Raises',
      muscleGroup: 'Shoulders',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Stand holding dumbbells in front of your thighs. Raise one arm at a time to shoulder height, keeping arm straight. Lower and repeat.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'shoulders_5',
      name: 'Face Pulls',
      muscleGroup: 'Shoulders',
      equipment: 'Cable Machine',
      difficulty: 'Intermediate',
      instructions:
          'Set cable at upper chest height with rope attachment. Pull toward your face, separating the rope ends. Squeeze shoulder blades together.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'shoulders_6',
      name: 'Elevated Pike Push-ups',
      muscleGroup: 'Shoulders',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Place feet on an elevated surface (chair or bed). Get into pike position with hips high. Lower head toward floor, then push back up.',
      defaultSets: 3,
      defaultReps: 8,
    ),
    Exercise(
      id: 'shoulders_7',
      name: 'Wall Handstand Hold',
      muscleGroup: 'Shoulders',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Kick up into a handstand against a wall. Hold position with arms straight, engaging shoulders. Build up hold time gradually.',
      defaultSets: 3,
      defaultReps: 1,
      defaultDuration: 20,
    ),
    Exercise(
      id: 'shoulders_8',
      name: 'Plank to Downward Dog',
      muscleGroup: 'Shoulders',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Start in a high plank. Push hips up and back into downward dog, pressing shoulders toward floor. Return to plank and repeat.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'shoulders_9',
      name: 'Prone I-Y-T Raises',
      muscleGroup: 'Shoulders',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lie face down. Raise arms straight ahead (I), then at 45 degrees (Y), then straight out (T). Hold each briefly. Great for shoulder health.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'shoulders_10',
      name: 'Hindu Push-ups',
      muscleGroup: 'Shoulders',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Start in downward dog. Swoop down, bringing chest near floor, then push up into upward dog. Reverse the motion back to start.',
      defaultSets: 3,
      defaultReps: 10,
    ),

    // BICEPS
    Exercise(
      id: 'biceps_1',
      name: 'Bicep Curls',
      muscleGroup: 'Biceps',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Stand holding dumbbells with palms facing forward. Curl the weights toward your shoulders. Lower with control.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'biceps_2',
      name: 'Hammer Curls',
      muscleGroup: 'Biceps',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Stand holding dumbbells with palms facing each other. Curl the weights toward your shoulders. Lower with control.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'biceps_3',
      name: 'Chin-ups',
      muscleGroup: 'Biceps',
      equipment: 'Pull-up Bar',
      difficulty: 'Intermediate',
      instructions:
          'Hang from a bar with palms facing you. Pull yourself up until your chin is above the bar. Lower yourself back down with control.',
      defaultSets: 3,
      defaultReps: 8,
    ),
    Exercise(
      id: 'biceps_4',
      name: 'Concentration Curls',
      muscleGroup: 'Biceps',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Sit on a bench, rest your elbow on your inner thigh. Curl the dumbbell toward your shoulder. Lower with control.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'biceps_5',
      name: 'Doorway Curls',
      muscleGroup: 'Biceps',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand in a doorway, grip the frame at waist height. Lean back with arms straight. Curl yourself up by bending elbows, keeping them fixed.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'biceps_6',
      name: 'Towel Curls',
      muscleGroup: 'Biceps',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Loop a towel under your foot. Hold both ends and curl upward while resisting with your leg. Control both the up and down motion.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'biceps_7',
      name: 'Inverted Curl Rows',
      muscleGroup: 'Biceps',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Lie under a table and grip the edge with palms facing you. Pull up focusing on curling with your biceps rather than pulling with back.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'biceps_8',
      name: 'Headbanger Pull-ups',
      muscleGroup: 'Biceps',
      equipment: 'Pull-up Bar',
      difficulty: 'Intermediate',
      instructions:
          'Hang from bar with chin-up grip. Pull up to the top, then push your body away from the bar and pull back in. Repeat at the top position.',
      defaultSets: 3,
      defaultReps: 8,
    ),

    // TRICEPS
    Exercise(
      id: 'triceps_1',
      name: 'Tricep Dips',
      muscleGroup: 'Triceps',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Place hands on a bench behind you with legs extended. Lower your body by bending elbows. Push back up to starting position.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'triceps_2',
      name: 'Tricep Pushdowns',
      muscleGroup: 'Triceps',
      equipment: 'Cable Machine',
      difficulty: 'Beginner',
      instructions:
          'Stand at a cable machine with rope or bar attachment at chest height. Push down until arms are fully extended. Return with control.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'triceps_3',
      name: 'Close-Grip Push-ups',
      muscleGroup: 'Triceps',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Perform a push-up with hands placed close together, directly under your chest. Keep elbows close to your body throughout.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'triceps_4',
      name: 'Overhead Tricep Extension',
      muscleGroup: 'Triceps',
      equipment: 'Dumbbells',
      difficulty: 'Beginner',
      instructions:
          'Hold a dumbbell overhead with both hands. Lower it behind your head by bending elbows. Extend arms back up.',
      defaultSets: 3,
      defaultReps: 12,
    ),

    // LEGS
    Exercise(
      id: 'legs_1',
      name: 'Squats',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand with feet shoulder-width apart. Lower your body by bending knees and pushing hips back. Return to standing.',
      defaultSets: 4,
      defaultReps: 15,
    ),
    Exercise(
      id: 'legs_2',
      name: 'Lunges',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Step forward with one leg, lowering your hips until both knees are bent at 90 degrees. Push back to starting position.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'legs_3',
      name: 'Leg Press',
      muscleGroup: 'Legs',
      equipment: 'Machine',
      difficulty: 'Beginner',
      instructions:
          'Sit on the leg press machine with feet on the platform. Push the platform away by extending your legs. Return with control.',
      defaultSets: 4,
      defaultReps: 12,
    ),
    Exercise(
      id: 'legs_4',
      name: 'Romanian Deadlift',
      muscleGroup: 'Legs',
      equipment: 'Barbell',
      difficulty: 'Intermediate',
      instructions:
          'Stand holding a barbell with feet hip-width apart. Hinge at hips, lowering the bar along your legs. Return to standing.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'legs_5',
      name: 'Leg Curls',
      muscleGroup: 'Legs',
      equipment: 'Machine',
      difficulty: 'Beginner',
      instructions:
          'Lie on a leg curl machine. Curl your legs toward your glutes by bending at the knees. Lower with control.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'legs_6',
      name: 'Calf Raises',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand on the edge of a step with heels hanging off. Rise up on your toes, then lower heels below the step level.',
      defaultSets: 3,
      defaultReps: 20,
    ),
    Exercise(
      id: 'legs_7',
      name: 'Bulgarian Split Squats',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Stand with one foot on a bench behind you. Lower your body until your front thigh is parallel to the ground. Push back up.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'legs_8',
      name: 'Jump Squats',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Perform a squat, then explosively jump up. Land softly and immediately go into the next squat. Keep your core tight throughout.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'legs_9',
      name: 'Pistol Squats',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Stand on one leg with other leg extended forward. Lower down into a single-leg squat, then push back up. Use support if needed.',
      defaultSets: 3,
      defaultReps: 6,
    ),
    Exercise(
      id: 'legs_10',
      name: 'Wall Sit',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lean against a wall and slide down until your thighs are parallel to the floor. Hold this position, keeping your back flat against the wall.',
      defaultSets: 3,
      defaultReps: 1,
      defaultDuration: 45,
    ),
    Exercise(
      id: 'legs_11',
      name: 'Glute Bridges',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lie on your back with knees bent and feet flat. Push through your heels to lift hips toward ceiling. Squeeze glutes at top, then lower.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'legs_12',
      name: 'Single Leg Deadlift',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Stand on one leg. Hinge forward at hips while extending the other leg behind you. Touch the floor if possible, then return to standing.',
      defaultSets: 3,
      defaultReps: 10,
    ),
    Exercise(
      id: 'legs_13',
      name: 'Step-ups',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand facing a sturdy chair or step. Step up with one foot, driving through the heel. Bring the other foot up, then step back down.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'legs_14',
      name: 'Reverse Lunges',
      muscleGroup: 'Legs',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand tall, step one foot backward and lower until both knees are at 90 degrees. Push through front foot to return to standing.',
      defaultSets: 3,
      defaultReps: 12,
    ),

    // CORE
    Exercise(
      id: 'core_1',
      name: 'Plank',
      muscleGroup: 'Core',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Hold a push-up position with weight on forearms. Keep your body in a straight line from head to heels.',
      defaultSets: 3,
      defaultReps: 1,
      defaultDuration: 30,
    ),
    Exercise(
      id: 'core_2',
      name: 'Crunches',
      muscleGroup: 'Core',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lie on your back with knees bent. Lift your shoulders off the ground by contracting your abs. Lower with control.',
      defaultSets: 3,
      defaultReps: 20,
    ),
    Exercise(
      id: 'core_3',
      name: 'Russian Twists',
      muscleGroup: 'Core',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Sit with knees bent and feet off the ground. Rotate your torso side to side, touching the ground beside you each time.',
      defaultSets: 3,
      defaultReps: 20,
    ),
    Exercise(
      id: 'core_4',
      name: 'Leg Raises',
      muscleGroup: 'Core',
      equipment: 'Bodyweight',
      difficulty: 'Intermediate',
      instructions:
          'Lie on your back with legs straight. Lift legs until perpendicular to the floor. Lower with control without touching the ground.',
      defaultSets: 3,
      defaultReps: 15,
    ),
    Exercise(
      id: 'core_5',
      name: 'Mountain Climbers',
      muscleGroup: 'Core',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Start in a push-up position. Drive one knee toward your chest, then quickly switch legs. Continue alternating rapidly.',
      defaultSets: 3,
      defaultReps: 20,
    ),
    Exercise(
      id: 'core_6',
      name: 'Dead Bug',
      muscleGroup: 'Core',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Lie on your back with arms extended toward ceiling and knees bent 90 degrees. Lower opposite arm and leg toward floor. Return and switch sides.',
      defaultSets: 3,
      defaultReps: 12,
    ),
    Exercise(
      id: 'core_7',
      name: 'Cable Woodchops',
      muscleGroup: 'Core',
      equipment: 'Cable Machine',
      difficulty: 'Intermediate',
      instructions:
          'Set cable at high position. Pull diagonally across your body from high to low, rotating your torso. Return with control.',
      defaultSets: 3,
      defaultReps: 12,
    ),

    // WARMUP
    Exercise(
      id: 'warmup_1',
      name: 'Jumping Jacks',
      muscleGroup: 'Warmup',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand with feet together and arms at sides. Jump while spreading legs and raising arms overhead. Jump back to starting position.',
      defaultSets: 1,
      defaultReps: 30,
    ),
    Exercise(
      id: 'warmup_2',
      name: 'Arm Circles',
      muscleGroup: 'Warmup',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Extend arms out to the sides. Make small circles, gradually increasing size. Reverse direction after half the reps.',
      defaultSets: 1,
      defaultReps: 20,
    ),
    Exercise(
      id: 'warmup_3',
      name: 'High Knees',
      muscleGroup: 'Warmup',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Run in place, bringing your knees up to hip height with each step. Pump your arms as you move.',
      defaultSets: 1,
      defaultReps: 30,
    ),
    Exercise(
      id: 'warmup_4',
      name: 'Leg Swings',
      muscleGroup: 'Warmup',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Hold onto a wall for balance. Swing one leg forward and backward in a controlled motion. Switch legs.',
      defaultSets: 1,
      defaultReps: 15,
    ),

    // COOLDOWN
    Exercise(
      id: 'cooldown_1',
      name: 'Standing Quad Stretch',
      muscleGroup: 'Cooldown',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand on one leg, pull the other foot toward your glutes. Hold for 20-30 seconds, then switch legs.',
      defaultSets: 1,
      defaultReps: 1,
      defaultDuration: 30,
    ),
    Exercise(
      id: 'cooldown_2',
      name: 'Hamstring Stretch',
      muscleGroup: 'Cooldown',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Sit with one leg extended and the other bent. Reach toward your toes on the extended leg. Hold, then switch.',
      defaultSets: 1,
      defaultReps: 1,
      defaultDuration: 30,
    ),
    Exercise(
      id: 'cooldown_3',
      name: 'Child\'s Pose',
      muscleGroup: 'Cooldown',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Kneel on the floor, sit back on your heels, and stretch your arms forward on the ground. Relax and breathe deeply.',
      defaultSets: 1,
      defaultReps: 1,
      defaultDuration: 45,
    ),
    Exercise(
      id: 'cooldown_4',
      name: 'Chest Doorway Stretch',
      muscleGroup: 'Cooldown',
      equipment: 'Bodyweight',
      difficulty: 'Beginner',
      instructions:
          'Stand in a doorway with arms on the frame at 90 degrees. Lean forward gently to stretch your chest. Hold.',
      defaultSets: 1,
      defaultReps: 1,
      defaultDuration: 30,
    ),
  ];

  static List<Exercise> getByMuscleGroup(String muscleGroup) {
    return exercises
        .where(
            (e) => e.muscleGroup.toLowerCase() == muscleGroup.toLowerCase())
        .toList();
  }

  static List<Exercise> getByEquipment(String equipment) {
    return exercises
        .where((e) => e.equipment.toLowerCase() == equipment.toLowerCase())
        .toList();
  }

  static List<Exercise> getByDifficulty(String difficulty) {
    return exercises
        .where((e) => e.difficulty.toLowerCase() == difficulty.toLowerCase())
        .toList();
  }

  static List<String> get allMuscleGroups {
    return exercises
        .map((e) => e.muscleGroup)
        .where((m) => m != 'Warmup' && m != 'Cooldown')
        .toSet()
        .toList();
  }

  static List<String> get allEquipment {
    return exercises.map((e) => e.equipment).toSet().toList();
  }
}
