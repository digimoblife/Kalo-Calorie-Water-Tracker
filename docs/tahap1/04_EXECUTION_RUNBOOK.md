# 📋 Atomic Execution Runbook — Phase 1

**Purpose:** Sequential, atomic instructions for autonomous agent execution.  
**Rule for Agent:** Complete one task at a time. Run verification command before moving to the next task. Do NOT bundle all changes at once.

---

## 🛠️ Step-by-Step Task Breakdown

### Task 1: Add Dependencies & String Contract
* **Goal:** Install required packages and register English strings.
* **Commands:**
  ```bash
  flutter pub add flutter_local_notifications:^18.0.1 timezone:^0.10.0 flutter_timezone:^3.0.1
  ```
* **Files to Edit:**
  * `lib/core/constants/app_strings.dart` (Append code from `03_STRINGS_CONTRACT.md`).
* **Verification:**
  ```bash
  flutter pub get
  flutter analyze lib/core/constants/app_strings.dart
  ```
* **DoD:** Dependencies resolved without version conflict, `AppStrings` contains all Phase 1 strings.

---

### Task 2: Configure Android Native Manifest
* **Goal:** Grant notification and boot permissions in Android.
* **Files to Edit:**
  * `android/app/src/main/AndroidManifest.xml` (Refer to `02_TDD_NOTIFICATIONS.md`).
* **Verification:**
  * Ensure `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>` is present.
  * Ensure `ScheduledNotificationBootReceiver` is declared inside `<application>`.
* **DoD:** Manifest XML is valid and formatted properly.

---

### Task 3: Build `GoRouter` Infrastructure
* **Goal:** Implement declarative routing and reactive redirection.
* **Files to Create:**
  * `lib/core/router/route_names.dart`
  * `lib/core/router/app_router.dart`
* **Implementation Details:**
  * Refer to `01_TDD_ROUTING.md`.
  * Define routes for `/login`, `/onboarding`, `/`, `/add-food`, `/create-food`, `/history`, `/profile`, `/recap`.
  * Implement `GoRouterRefreshStream(Supabase.instance.client.auth.onAuthStateChange)`.
  * Implement 404 Error screen with `AppStrings.pageNotFound`.
* **Verification:**
  ```bash
  flutter analyze lib/core/router/
  ```
* **DoD:** Router compiles with zero analyzer warnings.

---

### Task 4: Refactor `main.dart` & Migrate `Navigator` Calls
* **Goal:** Connect `GoRouter` to `MaterialApp.router` and replace imperative navigations.
* **Files to Edit:**
  * `lib/main.dart` (Replace `home: const AuthGate()` with `routerConfig: router`).
  * `lib/features/home/presentation/home_page.dart` (Replace `Navigator.push` with `context.push`).
  * `lib/features/profile/presentation/profile_page.dart` (Replace `Navigator.pop` with `context.pop`).
  * `lib/features/logging/presentation/add_food_page.dart` (Replace `Navigator.push` with `context.push`).
  * `lib/features/auth/presentation/onboarding_page.dart` (Replace `pushReplacement` with `context.go`).
* **Verification:**
  ```bash
  grep -rn "Navigator.push(" lib/
  flutter analyze
  ```
* **DoD:** `grep` shows zero `Navigator.push(` calls in migrated files. `flutter analyze` passes.

---

### Task 5: Implement `NotificationService`
* **Goal:** Create the local notification scheduler with timezone support.
* **Files to Create:**
  * `lib/core/services/notification_service.dart` (Refer to `02_TDD_NOTIFICATIONS.md`).
* **Implementation Details:**
  * Initialize plugins and timezones.
  * Setup channels: `meal_reminders` and `streak_alerts`.
  * Implement `scheduleDailyNotification()`, `scheduleMealReminders()`, and `cancelAll()`.
* **Verification:**
  ```bash
  flutter analyze lib/core/services/notification_service.dart
  ```
* **DoD:** Service compiles and handles background/foreground notification callbacks.

---

### Task 6: Implement Notification Preferences State & Profile UI
* **Goal:** Allow users to toggle notifications and set meal reminder times in Profile.
* **Files to Create / Edit:**
  * `lib/core/providers/notification_settings_provider.dart` (StateNotifier using `SharedPreferences`).
  * `lib/features/profile/presentation/profile_page.dart` (Add Notification Settings section).
* **UI Elements:**
  * Switch: Enable Notifications (`AppStrings.enableNotifications`).
  * Time Pickers: Breakfast, Lunch, Dinner.
  * Switch: Streak Saver (`AppStrings.streakSaverReminder`).
* **Verification:**
  ```bash
  flutter analyze lib/features/profile/presentation/profile_page.dart
  ```
* **DoD:** Preferences persist across app restarts and re-schedule notifications when times change.

---

### Task 7: Deep Link Payload Connection
* **Goal:** Connect notification clicks to target routes in `GoRouter`.
* **Files to Edit:**
  * `lib/main.dart` or router initialization logic.
* **Logic:**
  * Pass payload string (e.g., `/add-food?mealType=lunch`) to `router.push(payload)`.
  * Support app launch from terminated state (`getInitialNotificationPayload()`).
* **Verification:**
  ```bash
  flutter analyze
  ```
* **DoD:** Full end-to-end flow from notification click to screen transition is wired up.
