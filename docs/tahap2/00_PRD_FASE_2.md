# 📄 Product Requirements Document (PRD) — Kalo. Phase 2

**Project:** Kalo. (Calorie Tracker for Gen Z)  
**Target Release:** v1.4.0  
**Focus Area:** *Physical Health, Activity & Automated Metrics*  
**Platform:** Android (Flutter)  
**Date:** November 7, 2026  
**Language Standard:** **Strictly English** for all user-facing text (centralized in `AppStrings`)  
**Status:** Approved for Documentation & Review  

---

## 1. 🎯 Executive Summary & Objectives

### 1.1 Problem Statement
1. **One-Sided Energy Tracking (Intake Only):** Kalo. currently only tracks calories consumed. Active Gen Z users who work out, run, or walk regularly want to know their **Net Calories** ($\text{Calories In} - \text{Calories Burned}$) so they understand their actual daily energy balance.
2. **Disconnected Effort & Outcome:** Users log meals consistently, but cannot visualize the real physical payoff because weight is stored only as a single static value in the profile, without history or visual trend charts.
3. **Manual Data Entry Burden:** Having to log both meals and workouts manually increases friction. Fitness watches and Android phones already record steps and active energy via Google Health Connect.

### 1.2 Phase 2 Objectives
* **Complete Energy Equation (Net Calories):** Enable users to log physical exercises manually with MET-based calorie burn calculations, or sync them automatically.
* **Body Weight Progress & Charting:** Provide a dedicated Weight Tracking dashboard featuring interactive weight charts (`fl_chart`), milestone deltas, and BMI tracking.
* **Google Health Connect Integration:** Seamlessly read steps, active energy burned, and body weight from Google Health Connect.

### 1.3 Key Success Metrics
* **Feature Adoption:** $\ge 35\%$ of daily active users log at least one exercise or sync Health Connect data.
* **Weight Logging Frequency:** $\ge 60\%$ of users log weight at least once a week.
* **D30 Retention:** Increase by $+10\%$ driven by tangible progress visualization.

---

## 2. 🗺️ Scope

### In-Scope (Phase 2)
1. **Exercise & Net Calories**
   * Supabase table `exercise_logs`.
   * Standard library of 20+ common exercises with MET (Metabolic Equivalent of Task) values.
   * Custom exercise input (name, duration, estimated calories burned).
   * Updated Home dashboard formula:
     $$\text{Remaining Calories} = \text{Daily Target} - \text{Consumed} + \text{Burned}$$
2. **Body Weight Progress Tracker**
   * Supabase table `weight_logs`.
   * Log current weight with optional notes and date picker.
   * Interactive weight history line chart (`7D`, `30D`, `90D`, `All`) with trend lines.
   * BMI indicator with category tags (*Underweight*, *Normal*, *Overweight*, *Obese*).
   * Difference badge (e.g., *"-1.4 kg this month"*).
3. **Google Health Connect Sync**
   * Permissions: Read Steps, Read Active Calories Burned, Read Body Weight.
   * Manual "Sync Now" button + background periodic sync when app opens.
   * Auto-conversion of daily steps into burned calories if no dedicated workout is recorded.

### Out-of-Scope (Reserved for Phase 3)
* Home Screen Android AppWidget.
* Intermittent Fasting (IF) Timer.
* GPS route mapping / live workout tracking.

---

## 3. 🧩 Functional Specifications

### 3.1 Module 1: Exercise Logging & Net Calories

#### Formula & Logic
$$\text{Calories Burned} = \text{MET} \times \text{Weight (kg)} \times \left(\frac{\text{Duration (minutes)}}{60}\right)$$

Default Supported Exercise Categories:
* **Running:** 8.0 MET (Moderate), 11.5 MET (Fast)
* **Walking:** 3.5 MET (Brisk walking)
* **Cycling:** 7.5 MET (Moderate outdoor/indoor)
* **Strength Training:** 5.0 MET (Weightlifting / Calisthenics)
* **Swimming:** 6.0 MET (Laps)
* **HIIT / Jump Rope:** 10.0 MET
* **Yoga / Stretching:** 2.5 MET
* **Custom Workout:** User inputs duration and calories directly.

#### Dashboard Changes
* Hero Progress Ring: Displays **Net Calories**.
* Micro stats bar:
  * **Food Intake:** $+ \text{X kcal}$
  * **Exercise Burned:** $- \text{Y kcal}$
  * **Remaining:** $\text{Z kcal}$

---

### 3.2 Module 2: Body Weight Tracker & Line Chart

#### User Flow
1. User taps "Weight Progress" tile on Home or in Profile.
2. Displays hero summary: Current Weight, Total Change, Current BMI.
3. Interactive line graph powered by `fl_chart`:
   * Filter chips: `1W`, `1M`, `3M`, `All`.
   * Touch tooltip displaying exact date and weight.
   * Target weight reference horizontal dashed line.
4. "Log Weight" FAB / Button:
   * Number input (kg) with decimal support.
   * Date picker (defaults to today).
   * Optional notes (e.g., *"Morning before breakfast"*).

---

### 3.3 Module 3: Google Health Connect Integration

#### Sync Data Mapping
* **Steps:** Aggregate daily steps $\to$ calculated bonus calories.
* **Active Calories:** Direct read from Health Connect $\to$ logged as automated exercise.
* **Weight:** Read recent weight measurements $\to$ automatically updates `weight_logs` if newer.

#### Permission & Privacy
* Opt-in toggle in Profile: *"Connect with Health Connect"*.
* If Health Connect app is missing on Android $<14$, link user to Play Store download.
* Transparent explanation of read-only access.

---

## 4. ✅ Acceptance Criteria

- [ ] Exercise logs persist to Supabase `exercise_logs` and reflect immediately in dashboard Net Calories.
- [ ] Deleting an exercise log recalculates remaining calories correctly.
- [ ] Weight logs persist to Supabase `weight_logs` and update the line chart smoothly.
- [ ] BMI is calculated accurately using the user's height from `profiles`.
- [ ] Users can deny Health Connect permissions without app crashes or error popups.
- [ ] All user-facing text is strictly in English.
