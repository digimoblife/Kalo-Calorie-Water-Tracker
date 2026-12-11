class ExercisePreset {
  final String name;
  final String category;
  final double met;
  final String iconName;

  const ExercisePreset({
    required this.name,
    required this.category,
    required this.met,
    required this.iconName,
  });
}

const List<ExercisePreset> kExercisePresets = [
  ExercisePreset(name: 'Brisk Walking', category: 'Walking', met: 3.8, iconName: 'directions_walk'),
  ExercisePreset(name: 'Running (Moderate)', category: 'Running', met: 8.5, iconName: 'directions_run'),
  ExercisePreset(name: 'Running (Fast)', category: 'Running', met: 11.0, iconName: 'flash_on'),
  ExercisePreset(name: 'Cycling (Moderate)', category: 'Cycling', met: 7.0, iconName: 'directions_bike'),
  ExercisePreset(name: 'Weightlifting / Gym', category: 'Strength', met: 5.0, iconName: 'fitness_center'),
  ExercisePreset(name: 'Swimming (Laps)', category: 'Swimming', met: 6.5, iconName: 'pool'),
  ExercisePreset(name: 'HIIT / Jump Rope', category: 'HIIT', met: 10.0, iconName: 'timer'),
  ExercisePreset(name: 'Yoga / Pilates', category: 'Stretching', met: 2.8, iconName: 'self_improvement'),
  ExercisePreset(name: 'Badminton / Tennis', category: 'Sports', met: 7.0, iconName: 'sports_tennis'),
  ExercisePreset(name: 'Basketball / Football', category: 'Sports', met: 8.0, iconName: 'sports_soccer'),
];

/// Calories burned = MET * weight(kg) * (duration(min) / 60)
int calculateCaloriesBurned({
  required double met,
  required double userWeightKg,
  required int durationMinutes,
}) {
  return (met * userWeightKg * (durationMinutes / 60.0)).round();
}
