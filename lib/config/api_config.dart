/// API Configuration
class ApiConfig {
  /// ExerciseDB API Key from RapidAPI (not currently used - using local GIF mappings)
  static const String exerciseDbApiKey = '';

  /// Check if ExerciseDB API is configured
  static bool get isExerciseDbConfigured =>
      exerciseDbApiKey != 'YOUR_RAPIDAPI_KEY_HERE' &&
      exerciseDbApiKey.isNotEmpty;
}
