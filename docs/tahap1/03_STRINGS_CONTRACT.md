# 🔤 String Contract & Localization Dictionary (English Only)

**Target File:** `lib/core/constants/app_strings.dart`  
**Standard:** **Strictly English**  
**Constraint:** Under NO circumstances should any user-facing text be written in Indonesian or hardcoded into Flutter widgets.

---

## 1. 📋 Copy-Paste Ready Code for `AppStrings`

The agent MUST append the following static constants into the `AppStrings` class inside `lib/core/constants/app_strings.dart`:

```dart
  // ==========================================
  // Phase 1: Notifications & Settings
  // ==========================================
  static const String notifications = 'Notifications';
  static const String notificationsSubtitle = 'Manage your reminders and streak alerts';
  static const String enableNotifications = 'Enable Notifications';
  static const String mealReminders = 'Meal Reminders';
  static const String breakfastReminder = 'Breakfast Reminder';
  static const String lunchReminder = 'Lunch Reminder';
  static const String dinnerReminder = 'Dinner Reminder';
  static const String streakSaverReminder = 'Streak Saver Alert';
  static const String streakSaverSubtitle = 'Get reminded at 8:45 PM if you haven\'t logged any food today.';
  
  // In-App Permission Prompt
  static const String stayOnTrack = 'Stay on Track 🔥';
  static const String stayOnTrackDesc = 'Get gentle reminders at meal times and keep your daily streak alive. No spam, ever.';
  static const String enableReminders = 'Enable Reminders';
  static const String notNow = 'Not Now';

  // Notification Copy (Pushed to System Tray)
  static const String notifBreakfastTitle = "What's for breakfast? 🍳";
  static const String notifBreakfastBody = "Fuel your body before taking on the day!";
  static const String notifLunchTitle = "Lunch break time! 🥗";
  static const String notifLunchBody = "Keep your energy steady. Don't forget to log your meal!";
  static const String notifDinnerTitle = "Dinner is served! 🍲";
  static const String notifDinnerBody = "One more log to complete your daily nutrition goals.";
  static const String notifStreakTitle = "Don't lose your streak! 🔥";
  static const String notifStreakBody = "You haven't logged any food today. Keep the flame alive!";

  // Router / Error Page
  static const String pageNotFound = 'Page Not Found';
  static const String pageNotFoundDesc = 'The page you are looking for does not exist.';
  static const String backToHome = 'Back to Home';
```

---

## 2. 🛡️ Agent Validation Rules
1. Every new string rendered on screen must use `AppStrings.<variableName>`.
2. Do not use string interpolation directly in widgets for sentences (e.g., use formatted constants where appropriate).
3. If an error message or snackbar is shown, use English strings from `AppStrings`.
