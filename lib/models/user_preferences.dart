class UserPreferences {
  final String fitnessLevel; // beginner, intermediate, advanced
  final List<String> availableEquipment;
  final List<String> preferredMuscleGroups;
  final int workoutDuration; // in minutes
  final bool includeWarmup;
  final bool includeCooldown;

  UserPreferences({
    this.fitnessLevel = 'beginner',
    this.availableEquipment = const ['bodyweight'],
    this.preferredMuscleGroups = const [],
    this.workoutDuration = 30,
    this.includeWarmup = true,
    this.includeCooldown = true,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      fitnessLevel: json['fitnessLevel'] as String? ?? 'beginner',
      availableEquipment:
          List<String>.from(json['availableEquipment'] ?? ['bodyweight']),
      preferredMuscleGroups:
          List<String>.from(json['preferredMuscleGroups'] ?? []),
      workoutDuration: json['workoutDuration'] as int? ?? 30,
      includeWarmup: json['includeWarmup'] as bool? ?? true,
      includeCooldown: json['includeCooldown'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fitnessLevel': fitnessLevel,
      'availableEquipment': availableEquipment,
      'preferredMuscleGroups': preferredMuscleGroups,
      'workoutDuration': workoutDuration,
      'includeWarmup': includeWarmup,
      'includeCooldown': includeCooldown,
    };
  }

  UserPreferences copyWith({
    String? fitnessLevel,
    List<String>? availableEquipment,
    List<String>? preferredMuscleGroups,
    int? workoutDuration,
    bool? includeWarmup,
    bool? includeCooldown,
  }) {
    return UserPreferences(
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      availableEquipment: availableEquipment ?? this.availableEquipment,
      preferredMuscleGroups:
          preferredMuscleGroups ?? this.preferredMuscleGroups,
      workoutDuration: workoutDuration ?? this.workoutDuration,
      includeWarmup: includeWarmup ?? this.includeWarmup,
      includeCooldown: includeCooldown ?? this.includeCooldown,
    );
  }
}
