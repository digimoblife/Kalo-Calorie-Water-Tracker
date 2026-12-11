# 📋 Atomic Execution Runbook — Phase 2

**Purpose:** Sequential instructions for autonomous agent execution of Phase 2.  
**Rule for Agent:** Complete one task at a time. Run verification command before proceeding to the next.

---

## 🛠️ Step-by-Step Task Breakdown

### Task 1: Add Dependencies & String Contract
* **Goal:** Install `fl_chart` and `health`, and append English strings.
* **Commands:**
  ```bash
  flutter pub add fl_chart:^1.1.1 health:^13.1.2
  ```
* **Files to Edit:**
  * `lib/core/constants/app_strings.dart` (Append code from `04_STRINGS_CONTRACT.md`).
* **Verification:**
  ```bash
  flutter pub get
  flutter analyze lib/core/constants/app_strings.dart
  ```
* **DoD:** Dependencies installed without conflict, `AppStrings` contains all Phase 2 constants.

---

### Task 2: Supabase SQL Migrations
* **Goal:** Create database tables and RLS policies for `exercise_logs` and `weight_logs`.
* **Files to Create:**
  * `supabase_migrations/20261107_phase2_exercise_and_weight.sql` (Combine SQL from `01_TDD_EXERCISE_AND_NET_CALORIES.md` and `02_TDD_WEIGHT_PROGRESS.md`).
* **DoD:** SQL file committed in migrations directory ready to run on Supabase dashboard.

---

### Task 3: Exercise Repository & Logging UI
* **Goal:** Allow users to log exercises with MET calculations.
* **Files to Create:**
  * `lib/features/exercise/data/exercise_repository.dart`
  * `lib/features/exercise/presentation/log_exercise_sheet.dart`
* **Implementation Details:**
  * Preset selection (Running, Gym, Walking, etc.).
  * Live estimated calories calculation as user changes duration slider/input.
* **Verification:**
  ```bash
  flutter analyze lib/features/exercise/
  ```

---

### Task 4: Update Dashboard for Net Calories
* **Goal:** Reflect burned calories in remaining calories and hero progress ring.
* **Files to Edit:**
  * `lib/features/home/data/home_repository.dart` (Query `exercise_logs` and include `total_burned`).
  * `lib/features/home/presentation/home_page.dart` (Show burned calories chip and Net Calorie ring).
* **Verification:**
  ```bash
  flutter analyze lib/features/home/
  ```

---

### Task 5: Weight Tracker Page & Interactive Line Chart
* **Goal:** Build interactive weight history dashboard using `fl_chart`.
* **Files to Create:**
  * `lib/features/weight/data/weight_repository.dart`
  * `lib/features/weight/presentation/weight_page.dart`
  * `lib/features/weight/presentation/widgets/weight_line_chart.dart`
* **Router Integration:**
  * Add route `/weight` in `lib/core/router/route_names.dart` and `app_router.dart`.
* **Verification:**
  ```bash
  flutter analyze lib/features/weight/
  ```

---

### Task 6: Google Health Connect Service & Native Android
* **Goal:** Implement sync service and AndroidManifest permissions.
* **Files to Edit / Create:**
  * `android/app/src/main/AndroidManifest.xml` (Add Health Connect permissions and rationale activity).
  * `lib/core/services/health_connect_service.dart` (Fetch steps, calories, weight).
* **Verification:**
  ```bash
  flutter analyze lib/core/services/health_connect_service.dart
  ```

---

### Task 7: Profile Integration & Final QA
* **Goal:** Add Health Connect toggle and link to Weight Tracker in Profile.
* **Files to Edit:**
  * `lib/features/profile/presentation/profile_page.dart`
* **Verification:**
  ```bash
  flutter analyze
  flutter test
  ```
* **DoD:** Entire project passes static analysis and unit tests with 0 errors.
