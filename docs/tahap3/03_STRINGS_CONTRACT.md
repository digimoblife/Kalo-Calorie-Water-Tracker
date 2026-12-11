# 🔤 String Contract & Localization Dictionary (Phase 3 - English Only)

**Target File:** `lib/core/constants/app_strings.dart`  
**Standard:** **Strictly English**  
**Constraint:** Under NO circumstances should any user-facing text be written in Indonesian or hardcoded into widgets.

---

## 1. 📋 Copy-Paste Ready Code for `AppStrings`

The agent MUST append the following static constants into the `AppStrings` class inside `lib/core/constants/app_strings.dart`:

```dart
  // ==========================================
  // Phase 3: Android Home Screen Widget
  // ==========================================
  static const String homeWidget = 'Home Screen Widget';
  static const String widgetCalRemaining = 'kcal remaining';
  static const String widgetQuickAdd = 'Quick Add';
  static const String widgetUpdated = 'Widget updated';

  // ==========================================
  // Phase 3: Intermittent Fasting (IF) Timer
  // ==========================================
  static const String fastingTimer = 'Fasting Timer';
  static const String intermittentFasting = 'Intermittent Fasting';
  static const String startFasting = 'Start Fasting';
  static const String endFasting = 'End Fasting';
  static const String fastingInProgress = 'Fasting in Progress';
  static const String eatingWindowOpen = 'Eating Window Open';
  static const String goalReached = 'Fasting Goal Reached!';
  static const String timeRemaining = 'Time Remaining';
  static const String elapsed = 'Elapsed';
  static const String targetFastingTime = 'Target Fasting Time';
  static const String selectProtocol = 'Select Fasting Plan';
  static const String confirmEndFastTitle = 'End Fast Early?';
  static const String confirmEndFastDesc = 'You still have time remaining. Are you sure you want to end your fast now?';
  static const String keepFasting = 'Keep Fasting';
  static const String endFastNow = 'End Fast';

  // Notification Copy (Fasting)
  static const String notifFastingGoalReachedTitle = 'Fasting Goal Reached! 🎉';
  static const String notifFastingGoalReachedBody = 'Your target fast is complete. Your eating window is now open!';
  static const String notifFastClosingSoonTitle = 'Eating Window Closing in 30 Mins ⏳';
  static const String notifFastClosingSoonBody = 'Wrap up your final meal before your fasting window begins.';
```
