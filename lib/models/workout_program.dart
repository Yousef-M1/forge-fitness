class WorkoutProgram {
  final String id;
  final String name;
  final String description;
  final int daysPerWeek;
  final List<ProgramDay> days;
  final String difficulty;
  final String goal; // 'muscle', 'strength', 'general'

  WorkoutProgram({
    required this.id,
    required this.name,
    required this.description,
    required this.daysPerWeek,
    required this.days,
    required this.difficulty,
    required this.goal,
  });
}

class ProgramDay {
  final int dayNumber;
  final String name; // e.g., "Push Day", "Leg Day"
  final List<String> targetMuscles;
  final bool isRestDay;

  ProgramDay({
    required this.dayNumber,
    required this.name,
    required this.targetMuscles,
    this.isRestDay = false,
  });
}

class WorkoutPrograms {
  static final List<WorkoutProgram> all = [
    // Push/Pull/Legs - 6 days (or 3 days)
    WorkoutProgram(
      id: 'ppl',
      name: 'Push/Pull/Legs',
      description: 'Classic bodybuilding split. Train each muscle group twice per week.',
      daysPerWeek: 6,
      difficulty: 'Intermediate',
      goal: 'muscle',
      days: [
        ProgramDay(dayNumber: 1, name: 'Push Day', targetMuscles: ['Chest', 'Shoulders', 'Triceps']),
        ProgramDay(dayNumber: 2, name: 'Pull Day', targetMuscles: ['Back', 'Biceps']),
        ProgramDay(dayNumber: 3, name: 'Leg Day', targetMuscles: ['Legs', 'Core']),
        ProgramDay(dayNumber: 4, name: 'Push Day', targetMuscles: ['Chest', 'Shoulders', 'Triceps']),
        ProgramDay(dayNumber: 5, name: 'Pull Day', targetMuscles: ['Back', 'Biceps']),
        ProgramDay(dayNumber: 6, name: 'Leg Day', targetMuscles: ['Legs', 'Core']),
      ],
    ),

    // Upper/Lower - 4 days
    WorkoutProgram(
      id: 'upper_lower',
      name: 'Upper/Lower',
      description: 'Balanced split for strength and muscle. Great for intermediates.',
      daysPerWeek: 4,
      difficulty: 'Intermediate',
      goal: 'muscle',
      days: [
        ProgramDay(dayNumber: 1, name: 'Upper Body', targetMuscles: ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps']),
        ProgramDay(dayNumber: 2, name: 'Lower Body', targetMuscles: ['Legs', 'Core']),
        ProgramDay(dayNumber: 3, name: 'Upper Body', targetMuscles: ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps']),
        ProgramDay(dayNumber: 4, name: 'Lower Body', targetMuscles: ['Legs', 'Core']),
      ],
    ),

    // Full Body - 3 days
    WorkoutProgram(
      id: 'full_body',
      name: 'Full Body',
      description: 'Perfect for beginners. Hit every muscle each workout.',
      daysPerWeek: 3,
      difficulty: 'Beginner',
      goal: 'general',
      days: [
        ProgramDay(dayNumber: 1, name: 'Full Body A', targetMuscles: ['Chest', 'Back', 'Legs', 'Shoulders', 'Core']),
        ProgramDay(dayNumber: 2, name: 'Full Body B', targetMuscles: ['Chest', 'Back', 'Legs', 'Biceps', 'Triceps']),
        ProgramDay(dayNumber: 3, name: 'Full Body C', targetMuscles: ['Shoulders', 'Back', 'Legs', 'Core']),
      ],
    ),

    // Bro Split - 5 days
    WorkoutProgram(
      id: 'bro_split',
      name: 'Bro Split',
      description: 'One muscle group per day. Maximum focus and volume.',
      daysPerWeek: 5,
      difficulty: 'Advanced',
      goal: 'muscle',
      days: [
        ProgramDay(dayNumber: 1, name: 'Chest Day', targetMuscles: ['Chest']),
        ProgramDay(dayNumber: 2, name: 'Back Day', targetMuscles: ['Back']),
        ProgramDay(dayNumber: 3, name: 'Shoulder Day', targetMuscles: ['Shoulders']),
        ProgramDay(dayNumber: 4, name: 'Leg Day', targetMuscles: ['Legs']),
        ProgramDay(dayNumber: 5, name: 'Arm Day', targetMuscles: ['Biceps', 'Triceps']),
      ],
    ),

    // Strength - 4 days
    WorkoutProgram(
      id: 'strength',
      name: 'Strength Builder',
      description: 'Focus on the big lifts. Get stronger every week.',
      daysPerWeek: 4,
      difficulty: 'Intermediate',
      goal: 'strength',
      days: [
        ProgramDay(dayNumber: 1, name: 'Squat Focus', targetMuscles: ['Legs', 'Core']),
        ProgramDay(dayNumber: 2, name: 'Bench Focus', targetMuscles: ['Chest', 'Triceps', 'Shoulders']),
        ProgramDay(dayNumber: 3, name: 'Deadlift Focus', targetMuscles: ['Back', 'Legs']),
        ProgramDay(dayNumber: 4, name: 'Press Focus', targetMuscles: ['Shoulders', 'Triceps', 'Chest']),
      ],
    ),
  ];

  static WorkoutProgram? getById(String id) {
    try {
      return all.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<WorkoutProgram> getByDaysPerWeek(int days) {
    return all.where((p) => p.daysPerWeek <= days).toList();
  }

  static List<WorkoutProgram> getByGoal(String goal) {
    if (goal == 'build_muscle') {
      return all.where((p) => p.goal == 'muscle' || p.goal == 'general').toList();
    } else if (goal == 'get_stronger') {
      return all.where((p) => p.goal == 'strength' || p.goal == 'general').toList();
    }
    return all;
  }
}
