# 📋 Atomic Execution Runbook — Phase 3

**Purpose:** Sequential instructions for autonomous agent execution of Phase 3.  
**Rule for Agent:** Complete one task at a time. Run verification command before proceeding to the next.

---

## 🛠️ Step-by-Step Task Breakdown

### Task 1: Add Dependencies & String Contract
* **Goal:** Install `home_widget` and register English strings.
* **Commands:**
  ```bash
  flutter pub add home_widget:^0.7.0
  ```
* **Files to Edit:**
  * `lib/core/constants/app_strings.dart` (Append code from `03_STRINGS_CONTRACT.md`).
* **Verification:**
  ```bash
  flutter pub get
  flutter analyze lib/core/constants/app_strings.dart
  ```
* **DoD:** Package installed without conflict, `AppStrings` contains all Phase 3 constants.

---

### Task 2: Configure Android Native AppWidget Files
* **Goal:** Create layout XMLs, widget metadata, and Kotlin providers.
* **Files to Create:**
  * `android/app/src/main/res/layout/kalo_widget_small.xml`
  * `android/app/src/main/res/layout/kalo_widget_medium.xml`
  * `android/app/src/main/res/xml/kalo_widget_small_info.xml`
  * `android/app/src/main/res/xml/kalo_widget_medium_info.xml`
  * `android/app/src/main/kotlin/com/digimob/kalo_app/KaloSmallWidgetProvider.kt`
  * `android/app/src/main/kotlin/com/digimob/kalo_app/KaloMediumWidgetProvider.kt`
* **Files to Edit:**
  * `android/app/src/main/AndroidManifest.xml` (Register widget receivers).
* **DoD:** Native XML and Kotlin files compile cleanly.

---

### Task 3: Implement `HomeWidgetService` & Trigger Hooks
* **Goal:** Sync dashboard data to Android widgets automatically.
* **Files to Create / Edit:**
  * `lib/core/services/home_widget_service.dart`
  * Hook `HomeWidgetService.syncWidgetData` in `HomeRepository` and `FoodRepository`.
* **Verification:**
  ```bash
  flutter analyze lib/core/services/home_widget_service.dart
  ```

---

### Task 4: Fasting State Management & Notifier
* **Goal:** Build persistent state for Intermittent Fasting protocols.
* **Files to Create:**
  * `lib/features/fasting/data/fasting_repository.dart`
  * `lib/features/fasting/data/fasting_providers.dart`
* **Implementation Details:**
  * Protocols: 16:8, 18:6, 20:4, 14:10, Custom.
  * Persist `isFasting`, `startTime`, and `targetHours` in `SharedPreferences`.
* **Verification:**
  ```bash
  flutter analyze lib/features/fasting/
  ```

---

### Task 5: Fasting Timer UI & Countdown Ring
* **Goal:** Create interactive circular fasting countdown widget.
* **Files to Create:**
  * `lib/features/fasting/presentation/fasting_page.dart`
  * `lib/features/fasting/presentation/widgets/fasting_countdown_ring.dart`
* **Router Integration:**
  * Register route `/fasting` in `lib/core/router/route_names.dart` and `app_router.dart`.
* **Verification:**
  ```bash
  flutter analyze lib/features/fasting/
  ```

---

### Task 6: Fasting Notification Alarms
* **Goal:** Trigger notification alerts when eating window opens or fast ends.
* **Files to Edit:**
  * `lib/core/services/notification_service.dart` (Add fasting notification channel and scheduler).
* **Verification:**
  ```bash
  flutter analyze lib/core/services/notification_service.dart
  ```

---

### Task 7: Dashboard Widget Card & Final QA
* **Goal:** Place Fasting Widget Card on Home dashboard and run full QA matrix.
* **Files to Edit:**
  * `lib/features/home/presentation/home_page.dart` (Add Fasting status glance card).
* **Verification:**
  ```bash
  flutter analyze
  flutter test
  ```
* **DoD:** Full Phase 3 suite passes static analysis and tests with 0 errors.
