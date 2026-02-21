class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final String equipment;
  final String difficulty;
  final String instructions;
  final String? imageUrl;
  final String? animationUrl; // GIF or video URL
  final List<String> tips;
  final List<String> secondaryMuscles;
  final int defaultSets;
  final int defaultReps;
  final int? defaultDuration; // in seconds, for timed exercises

  Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.difficulty,
    required this.instructions,
    this.imageUrl,
    this.animationUrl,
    this.tips = const [],
    this.secondaryMuscles = const [],
    this.defaultSets = 3,
    this.defaultReps = 10,
    this.defaultDuration,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      muscleGroup: json['muscleGroup'] as String,
      equipment: json['equipment'] as String,
      difficulty: json['difficulty'] as String,
      instructions: json['instructions'] as String,
      imageUrl: json['imageUrl'] as String?,
      animationUrl: json['animationUrl'] as String?,
      tips: (json['tips'] as List<dynamic>?)?.cast<String>() ?? [],
      secondaryMuscles: (json['secondaryMuscles'] as List<dynamic>?)?.cast<String>() ?? [],
      defaultSets: json['defaultSets'] as int? ?? 3,
      defaultReps: json['defaultReps'] as int? ?? 10,
      defaultDuration: json['defaultDuration'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'equipment': equipment,
      'difficulty': difficulty,
      'instructions': instructions,
      'imageUrl': imageUrl,
      'animationUrl': animationUrl,
      'tips': tips,
      'secondaryMuscles': secondaryMuscles,
      'defaultSets': defaultSets,
      'defaultReps': defaultReps,
      'defaultDuration': defaultDuration,
    };
  }
}
