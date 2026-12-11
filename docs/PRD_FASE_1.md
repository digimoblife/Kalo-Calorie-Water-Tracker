# 📄 Product Requirements Document (PRD) — Kalo. Phase 1

**Project:** Kalo. (Calorie Tracker for Gen Z)  
**Target Release:** v1.3.0  
**Focus Area:** *Foundation & Engagement Loop*  
**Platform:** Android (Flutter)  
**Date:** November 7, 2026  
**Language Standard:** **Strictly English** for all user-facing text (centralized in `AppStrings`)  
**Status:** Ready for Implementation  

---

## 1. 🎯 Executive Summary & Objectives

### 1.1 Problem Statement
1. **Imperative & Fragmented Navigation:** Navigation currently relies on manual `Navigator.push(MaterialPageRoute(...))` calls and an imperative `StreamBuilder` in `AuthGate`. This prevents proper *deep linking*, creates hurdles for notification-driven routing, and increases the risk of memory leaks and back-stack desynchronization.
2. **Broken Habit Loop (User Churn):** Calorie tracking fundamentally depends on daily habit formation. Without gentle, proactive local reminders at meal times, users forget to log $\to$ streak breaks $\to$ motivation drops $\to$ user churns.

### 1.2 Phase 1 Objectives
* **Modern Navigation Foundation:** Replace imperative navigation with declarative **`go_router`**, enabling reactive auth redirection, nested routing, and deep linking.
* **Daily Engagement Scheduler:** Implement a smart **local notification service** that nudges users at key meal windows and rescues active streaks before midnight.
* **Seamless Notification Deep-Linking:** Tapping a notification navigates directly to the relevant action screen (e.g., a 12:30 PM lunch reminder opens `/add-food?mealType=lunch`).
* **Language Consistency:** Strictly adhere to the project's **English** language standard for all user-visible text via `AppStrings`.

### 1.3 Key Success Metrics
* **Notification Click-Through Rate (CTR):** $\ge 15\%$ of delivered notifications.
* **D7 User Retention:** $\ge +12\%$ uplift within 3 weeks of release.
* **Navigation Stability:** $0$ auth-loop or stuck-on-splash session desync regressions.

---

## 2. 🗺️ Scope

### In-Scope (Phase 1)
1. **Declarative Routing (`go_router`)**
   * Migrate all existing application screens to declarative routes.
   * Reactive `redirect` logic based on Supabase Auth session & profile completeness (`onboarding`).
   * Internal deep-link handler (`kalo://app/...`).
   * Minimalist, on-brand 404 / Error screen in English.
2. **Local Notification Scheduler (`flutter_local_notifications` + `timezone`)**
   * Daily scheduled meal reminders: Breakfast, Lunch, Dinner.
   * Emergency reminder: *"Streak Saver"* at 20:45 if no food has been logged today.
   * *Smart Deep-Link Routing*: Tapping a reminder opens `/add-food?mealType=<type>`.
   * User-friendly Android 13+ permission workflow (`POST_NOTIFICATIONS`).
   * Reboot resilience (`RECEIVE_BOOT_COMPLETED`).
3. **Notification Preferences in Profile Page**
   * Master toggle for enabling/disabling notifications.
   * Custom time pickers for Breakfast, Lunch, and Dinner.
   * Streak alert toggle.
4. **Centralized English Localization (`AppStrings`)**
   * Add all newly introduced notification and router strings into `lib/core/constants/app_strings.dart`.

### Out-of-Scope (Reserved for Phase 2 & 3)
* Exercise tracking & Net Calories calculation.
* Google Health Connect integration & Body Weight progress charts.
* Home Screen Android AppWidget & Intermittent Fasting Timer.
* Remote Push Notifications via Firebase Cloud Messaging (FCM).

---

## 3. 🧩 Functional Specifications

### 3.1 Module 1: Declarative Navigation (`go_router`)

#### Route Hierarchy & URL Schema

| Path | Route Name | Parameters / Query | Page Description | Access Control |
|---|---|---|---|---|
| `/login` | `login` | - | Sign In / Sign Up Form | Public |
| `/onboarding` | `onboarding` | - | Physical data & TDEE setup | Auth Only (Profile incomplete) |
| `/` atau `/home` | `home` | - | Main Dashboard (Calories, Water, Streak) | Auth Only |
| `/add-food` | `add-food` | `?mealType=breakfast\|lunch\|dinner\|snack` | Food Search & Logging | Auth Only |
| `/create-food` | `create-food` | - | Create Custom / Crowdsourced Food | Auth Only |
| `/history` | `history` | - | Consumption History by Date | Auth Only |
| `/profile` | `profile` | - | Profile, Target & Notification Settings | Auth Only |
| `/recap` | `recap` | - | Monthly Kalo. Wrapped & Share Card | Auth Only |

#### Reactive Auth Redirection Flow

```mermaid
flowchart TD
    Start([App Opened / Deep Link]) --> CheckAuth{Is User Authenticated?}
    CheckAuth -- No --> IsLoginRoute{Current route is /login?}
    IsLoginRoute -- Yes --> RenderPage[Display Login Page]
    IsLoginRoute -- No --> RedirectLogin[Redirect to /login]
    
    CheckAuth -- Yes --> CheckProfile{Profile Complete?\n(height != null)}
    CheckProfile -- Incomplete --> IsOnboarding{Current route is /onboarding?}
    IsOnboarding -- Yes --> RenderOnboarding[Display Onboarding Page]
    IsOnboarding -- No --> RedirectOnboarding[Redirect to /onboarding]
    
    CheckProfile -- Complete --> CheckCurrent{Current route is /login or /onboarding?}
    CheckCurrent -- Yes --> RedirectHome[Redirect to /home]
    CheckCurrent -- No --> AllowTarget[Allow Target Route]
```

---

### 3.2 Module 2: Local Push Notification Scheduler

#### 1. Notification Schedule & English Copywriting (Gen Z Tone)

> [!IMPORTANT]
> All strings must be registered in `AppStrings` and use clean, supportive, non-intrusive English.

| ID | Category | Default Time | Channel ID | Title (`AppStrings`) | Body (`AppStrings`) | Deep Link Target |
|---|---|---|---|---|---|---|
| `101` | Breakfast | 08:00 | `meal_reminders` | What's for breakfast? 🍳 | Fuel your body before taking on the day! | `/add-food?mealType=breakfast` |
| `102` | Lunch | 12:30 | `meal_reminders` | Lunch break time! 🥗 | Keep your energy steady. Don't forget to log your meal! | `/add-food?mealType=lunch` |
| `103` | Dinner | 19:00 | `meal_reminders` | Dinner is served! 🍲 | One more log to complete your daily nutrition goals. | `/add-food?mealType=dinner` |
| `104` | Streak Saver 🔥 | 20:45 | `streak_alerts` | Don't lose your streak! 🔥 | You haven't logged any food today. Keep the flame alive! | `/add-food` |

#### 2. Android 13+ Runtime Permission Flow
* Do **NOT** prompt for notification permissions immediately upon first app launch.
* Present a gentle in-app bottom sheet after the user completes Onboarding or logs their first food item:
  * **Header:** *"Stay on Track 🔥"*
  * **Description:** *"Get timely reminders for your meals and keep your daily streak alive. No spam, ever."*
  * **Primary Action:** *"Enable Reminders"* (triggers Android system prompt)
  * **Secondary Action:** *"Not Now"*

---

### 3.3 Module 3: Notification Settings in Profile Page

Add a dedicated **"Notifications"** section inside `ProfilePage`:
* **Master Switch:** "Allow Notifications" (toggles all scheduled alarms on/off).
* **Meal Reminder Times:** Tappable time pickers:
  * Breakfast (`08:00`)
  * Lunch (`12:30`)
  * Dinner (`19:00`)
* **Streak Rescue Alert:** Switch for evening emergency reminder (`20:45`).
* Stored locally via `SharedPreferences`.

---

## 4. 🛠️ Technical Specifications & Architecture

### 4.1 Required Dependencies in `pubspec.yaml`

```yaml
dependencies:
  go_router: ^17.0.1                    # Pre-installed, ready for configuration
  flutter_local_notifications: ^18.0.1   # Local Android notifications
  timezone: ^0.10.0                     # Timezone-aware precision scheduling
  flutter_timezone: ^3.0.1              # Device timezone detection
```

### 4.2 Native Android Configuration

#### `android/app/src/main/AndroidManifest.xml`
Permissions and broadcast receivers:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Android 13+ Notification Permission -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    
    <!-- Exact Alarm & Boot Permissions -->
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.USE_EXACT_ALARM"/>

    <application ...>
        <!-- Re-schedules active alarms after device reboots -->
        <receiver android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
        ...
    </application>
</manifest>
```

### 4.3 Architecture & Directory Layout

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_strings.dart          # Centralized English strings (updated)
│   │   └── supabase_constants.dart
│   ├── router/
│   │   ├── app_router.dart           # GoRouter instance, routes, & auth redirect
│   │   └── route_names.dart          # Route path and name constants
│   ├── services/
│   │   ├── notification_service.dart # Local notification scheduler & channels
│   │   └── streak_service.dart
│   └── providers/
│       └── notification_provider.dart# Notification preferences StateNotifier
```

### 4.4 New `AppStrings` Additions

```dart
// Notifications
static const String notifications = 'Notifications';
static const String enableNotifications = 'Enable Notifications';
static const String mealReminders = 'Meal Reminders';
static const String breakfastReminder = 'Breakfast Reminder';
static const String lunchReminder = 'Lunch Reminder';
static const String dinnerReminder = 'Dinner Reminder';
static const String streakSaverReminder = 'Streak Saver Alert';
static const String stayOnTrack = 'Stay on Track 🔥';
static const String stayOnTrackDesc = 'Get timely reminders for your meals and keep your streak alive. No spam, ever.';
static const String enableReminders = 'Enable Reminders';
static const String notNow = 'Not Now';

// Notification Copy
static const String notifBreakfastTitle = "What's for breakfast? 🍳";
static const String notifBreakfastBody = "Fuel your body before taking on the day!";
static const String notifLunchTitle = "Lunch break time! 🥗";
static const String notifLunchBody = "Keep your energy steady. Don't forget to log your meal!";
static const String notifDinnerTitle = "Dinner is served! 🍲";
static const String notifDinnerBody = "One more log to complete your daily nutrition goals.";
static const String notifStreakTitle = "Don't lose your streak! 🔥";
static const String notifStreakBody = "You haven't logged any food today. Keep the flame alive!";
```

---

## 5. ✅ Acceptance Criteria

### Category A: Declarative Routing (`go_router`)
- [ ] Unauthenticated users attempting to access any protected route are redirected to `/login`.
- [ ] Newly registered users missing physical data are redirected to `/onboarding`.
- [ ] Authenticated users with complete profiles cannot navigate back to `/login` or `/onboarding`.
- [ ] Deep linking directly navigates to the target page with query parameters parsed correctly.
- [ ] Android hardware/system back button behavior respects the natural navigation history stack.

### Category B: Notifications & English Copy
- [ ] All notifications display strictly in English as defined in `AppStrings`.
- [ ] Notifications trigger accurately at the scheduled local times across all time zones.
- [ ] Tapping a notification when the app is terminated opens the app and directly pushes the `/add-food` page with the corresponding meal category.
- [ ] Tapping a notification when the app is in the background transitions smoothly to the target screen without reloading the entire app.
- [ ] Notification schedules persist and restore properly across device reboots (`RECEIVE_BOOT_COMPLETED`).
- [ ] Users can toggle individual meal times and streak alerts in Profile settings, and changes take effect immediately.

---

## 6. 📅 Implementation Steps

1. **Step 1: `AppStrings` & `go_router` Setup (1–2 Days)**
   * Add new English notification and router strings to `AppStrings`.
   * Create `app_router.dart` listening to `onAuthStateChange`.
   * Replace `MaterialApp(home: AuthGate())` in `main.dart` with `MaterialApp.router(...)`.
   * Refactor all `Navigator.push` calls to `context.go()` / `context.push()`.
2. **Step 2: Native Android & Notification Service (1–2 Days)**
   * Configure `AndroidManifest.xml` permissions and boot receiver.
   * Implement `NotificationService` with timezone initialization.
   * Configure notification channels (`meal_reminders`, `streak_alerts`).
3. **Step 3: Deep Link & Response Handling (1 Day)**
   * Attach `onDidReceiveNotificationResponse` to pass payloads into `go_router`.
4. **Step 4: Profile Settings UI & Verification (1 Day)**
   * Build the notification preference controls in `ProfilePage`.
   * Test background, terminated, reboot, and permission scenarios.
