class UserProfile {
  final String name;
  final String goal; // 'build_muscle', 'lose_fat', 'get_stronger', 'stay_fit'
  final String experienceLevel; // 'beginner', 'intermediate', 'advanced'
  final String workoutLocation; // 'gym' or 'home'
  final List<String> equipment; // Available equipment (auto-set based on location)
  final int daysPerWeek; // 3, 4, 5, or 6
  final String selectedProgram; // 'ppl', 'upper_lower', 'full_body', 'bro_split'
  final int currentWeek;
  final int currentDay; // Day in the program (1-indexed)
  final DateTime? lastWorkoutDate;
  final bool onboardingComplete;

  UserProfile({
    this.name = '',
    this.goal = 'build_muscle',
    this.experienceLevel = 'beginner',
    this.workoutLocation = 'gym',
    this.equipment = const ['Bodyweight'],
    this.daysPerWeek = 3,
    this.selectedProgram = 'full_body',
    this.currentWeek = 1,
    this.currentDay = 1,
    this.lastWorkoutDate,
    this.onboardingComplete = false,
  });

  UserProfile copyWith({
    String? name,
    String? goal,
    String? experienceLevel,
    String? workoutLocation,
    List<String>? equipment,
    int? daysPerWeek,
    String? selectedProgram,
    int? currentWeek,
    int? currentDay,
    DateTime? lastWorkoutDate,
    bool? onboardingComplete,
  }) {
    return UserProfile(
      name: name ?? this.name,
      goal: goal ?? this.goal,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      workoutLocation: workoutLocation ?? this.workoutLocation,
      equipment: equipment ?? this.equipment,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      selectedProgram: selectedProgram ?? this.selectedProgram,
      currentWeek: currentWeek ?? this.currentWeek,
      currentDay: currentDay ?? this.currentDay,
      lastWorkoutDate: lastWorkoutDate ?? this.lastWorkoutDate,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      goal: json['goal'] ?? 'build_muscle',
      experienceLevel: json['experienceLevel'] ?? 'beginner',
      workoutLocation: json['workoutLocation'] ?? 'gym',
      equipment: List<String>.from(json['equipment'] ?? ['Bodyweight']),
      daysPerWeek: json['daysPerWeek'] ?? 3,
      selectedProgram: json['selectedProgram'] ?? 'full_body',
      currentWeek: json['currentWeek'] ?? 1,
      currentDay: json['currentDay'] ?? 1,
      lastWorkoutDate: json['lastWorkoutDate'] != null
          ? DateTime.parse(json['lastWorkoutDate'])
          : null,
      onboardingComplete: json['onboardingComplete'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'goal': goal,
      'experienceLevel': experienceLevel,
      'workoutLocation': workoutLocation,
      'equipment': equipment,
      'daysPerWeek': daysPerWeek,
      'selectedProgram': selectedProgram,
      'currentWeek': currentWeek,
      'currentDay': currentDay,
      'lastWorkoutDate': lastWorkoutDate?.toIso8601String(),
      'onboardingComplete': onboardingComplete,
    };
  }

  // Get goal display name
  String get goalDisplayName {
    switch (goal) {
      case 'build_muscle':
        return 'Build Muscle';
      case 'lose_fat':
        return 'Lose Fat';
      case 'get_stronger':
        return 'Get Stronger';
      case 'stay_fit':
        return 'Stay Fit';
      default:
        return 'Build Muscle';
    }
  }

  // Get program display name
  String get programDisplayName {
    switch (selectedProgram) {
      case 'ppl':
        return 'Push/Pull/Legs';
      case 'upper_lower':
        return 'Upper/Lower';
      case 'full_body':
        return 'Full Body';
      case 'bro_split':
        return 'Bro Split';
      default:
        return 'Full Body';
    }
  }

  // Get location display name
  String get locationDisplayName {
    switch (workoutLocation) {
      case 'gym':
        return 'Gym';
      case 'home':
        return 'Home';
      default:
        return 'Gym';
    }
  }

  // Get equipment list based on workout location
  static List<String> getEquipmentForLocation(String location) {
    if (location == 'gym') {
      return [
        'Bodyweight',
        'Barbell',
        'Dumbbells',
        'Cable Machine',
        'Machine',
        'Pull-up Bar',
      ];
    } else {
      // Home workouts - bodyweight focused
      return [
        'Bodyweight',
        'Pull-up Bar', // Optional home equipment
      ];
    }
  }
}
