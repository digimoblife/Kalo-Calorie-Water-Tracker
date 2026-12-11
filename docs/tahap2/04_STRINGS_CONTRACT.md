# 🔤 String Contract & Localization Dictionary (Phase 2 - English Only)

**Target File:** `lib/core/constants/app_strings.dart`  
**Standard:** **Strictly English**  
**Constraint:** Under NO circumstances should any user-facing text be written in Indonesian or hardcoded into widgets.

---

## 1. 📋 Copy-Paste Ready Code for `AppStrings`

The agent MUST append the following static constants into the `AppStrings` class inside `lib/core/constants/app_strings.dart`:

```dart
  // ==========================================
  // Phase 2: Exercise & Net Calories
  // ==========================================
  static const String exercise = 'Exercise';
  static const String logExercise = 'Log Exercise';
  static const String exercises = 'Exercises';
  static const String caloriesBurned = 'Calories Burned';
  static const String burned = 'Burned';
  static const String durationMinutes = 'Duration (minutes)';
  static const String selectExercise = 'Select Exercise';
  static const String customExercise = 'Custom Workout';
  static const String exerciseLogged = 'Exercise logged successfully!';
  static const String noExerciseToday = 'No exercise logged today.';
  static const String netCalories = 'Net Calories';
  static const String netCaloriesSubtitle = 'Food Intake − Exercise Burned';
  static const String estBurn = 'Estimated Burn';

  // ==========================================
  // Phase 2: Body Weight Tracker
  // ==========================================
  static const String weightTracker = 'Weight Tracker';
  static const String logWeight = 'Log Weight';
  static const String currentWeight = 'Current Weight';
  static const String weightHistory = 'Weight History';
  static const String targetWeight = 'Target Weight';
  static const String weightDifference = 'Weight Difference';
  static const String weightLogged = 'Weight logged successfully!';
  static const String notesOptional = 'Notes (Optional)';
  static const String notesHint = 'e.g. After morning run';
  static const String bmi = 'BMI';
  static const String underweight = 'Underweight';
  static const String normalWeight = 'Normal';
  static const String overweight = 'Overweight';
  static const String obese = 'Obese';
  static const String filter7D = '7D';
  static const String filter30D = '30D';
  static const String filter90D = '90D';
  static const String filterAll = 'All';

  // ==========================================
  // Phase 2: Google Health Connect
  // ==========================================
  static const String healthConnect = 'Google Health Connect';
  static const String syncHealthConnect = 'Sync Health Connect';
  static const String syncNow = 'Sync Now';
  static const String healthConnectSubtitle = 'Sync steps, workouts, and weight automatically';
  static const String healthConnectConnected = 'Connected to Health Connect';
  static const String healthConnectPermissionDenied = 'Health Connect permissions were denied.';
  static const String healthConnectSynced = 'Health data synced successfully!';
  static const String stepsToday = 'Steps Today';
```
