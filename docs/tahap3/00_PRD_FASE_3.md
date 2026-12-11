# 📄 Product Requirements Document (PRD) — Kalo. Phase 3

**Project:** Kalo. (Calorie Tracker for Gen Z)  
**Target Release:** v1.5.0  
**Focus Area:** *OS Integration & Habit Stickiness*  
**Platform:** Android (Flutter)  
**Date:** November 7, 2026  
**Language Standard:** **Strictly English** for all user-facing text (centralized in `AppStrings`)  
**Status:** Approved for Documentation & Review  

---

## 1. 🎯 Executive Summary & Objectives

### 1.1 Problem Statement
1. **Passive App Abandonment:** Users have to remember to unlock their phone, find the Kalo. app icon, and open it. Having zero presence on the Android Home Screen means out-of-sight, out-of-mind.
2. **Growing Gen Z Trend (Intermittent Fasting):** Intermittent Fasting (IF) is one of the most widely adopted dietary patterns among Gen Z and fitness enthusiasts. Users currently use separate third-party apps (e.g. Zero, Simple) just for fasting timers, cluttering their daily routine.

### 1.2 Phase 3 Objectives
* **Glanceable OS Presence (Android AppWidget):** Enable users to place clean, monochrome Android Home Screen widgets that show remaining calories, streak flame 🔥, and water level, with a single-tap shortcut to log food.
* **Native Fasting Timer:** Integrate a clean, zero-friction Intermittent Fasting timer directly into Kalo., notifying users when their eating window opens and closes.

### 1.3 Key Success Metrics
* **Widget Installation Rate:** $\ge 25\%$ of active Android users add a Kalo. widget to their home screen.
* **Logging Velocity:** Time to initiate food logging drops from ~4.5 seconds to $<1.5$ seconds via widget quick-add.
* **Daily Engagement:** Average app sessions increase from $3.2$ to $\ge 4.5$ sessions/day.

---

## 2. 🗺️ Scope

### In-Scope (Phase 3)
1. **Android Home Screen Widget (`home_widget`)**
   * **Mini Widget (2x2):** Sisa kalori, target vs consumed, streak counter 🔥, quick-add button.
   * **Medium Widget (4x2):** Full calorie breakdown (Consumed, Burned, Remaining), water intake bar, and direct meal logging shortcuts (Breakfast, Lunch, Dinner).
   * Realtime sync: Automatically updates widget state whenever food, exercise, or water is logged/deleted in the app.
   * Single-tap deep linking: Tapping the widget opens Kalo. directly to `/add-food`.
2. **Intermittent Fasting (IF) Timer**
   * Fasting Protocols:
     * **16:8 (Most Popular):** 16 hours fasting, 8 hours eating window.
     * **18:6 (Intermediate):** 18 hours fasting, 6 hours eating window.
     * **20:4 (Warrior Diet):** 20 hours fasting, 4 hours eating window.
     * **14:10 (Circadian):** Gentle beginner fasting.
     * **Custom:** User chooses start time and duration.
   * Visual Countdown Timer on Dashboard: Circular progress showing elapsed fasting percentage and time remaining.
   * Smart Notifications via `NotificationService`:
     * *"Fasting Goal Reached! 🍳"* — Your eating window is now open.
     * *"Eating Window Closing in 30 Mins ⏳"* — Wrap up your daily meals.
     * *"Fasting Started 🌙"* — Stay hydrated with water.

---

## 3. 🧩 Functional Specifications

### 3.1 Module 1: Android AppWidget

```
┌──────────────────────────────────────┐
│  Kalo.                 🔥 12 Days    │
│                                      │
│     ◕  1,420 kcal remaining          │
│        Target: 2,000 | Burned: 320   │
│                                      │
│  💧 Water: 1,500 / 2,000 ml (75%)   │
│  [ + Breakfast ]  [ + Lunch ]  [ + ] │
└──────────────────────────────────────┘
```

#### Widget Sync Lifecycle:
* Whenever `food_repository.logFood()` or `deleteFoodLog()` completes $\to$ trigger `HomeWidget.saveWidgetData()` and `HomeWidget.updateWidget()`.
* Whenever water is added $\to$ update water progress in widget.
* At midnight $\to$ daily alarms reset consumed calories.

---

### 3.2 Module 2: Intermittent Fasting (IF) Timer

#### State Machine & Protocol Details:
* States: `Fasting` $\to$ `Eating Window Open` $\to$ `Fasting`
* User can:
  * Tap **"Start Fasting"** (starts timer from current timestamp or custom past time).
  * Tap **"End Fasting"** (prompts for confirmation and logs completed fast duration).
  * Switch fasting protocol at any time in Fasting Settings.
* Notifications are automatically scheduled via `NotificationService` when a fast begins:
  * Alarm 1: Triggered at `startTime + targetHours` (Eating window opens).
  * Alarm 2: Triggered at `startTime + 24Hours` (Eating window closes / Fasting begins again).

---

## 4. ✅ Acceptance Criteria

- [ ] Android Home Screen Widget (2x2 and 4x2) can be placed on home screen from Android widget drawer.
- [ ] Widget data updates immediately after logging food, logging exercise, or adding water in the app.
- [ ] Tapping the "+" shortcut button on the widget launches Kalo. directly to `/add-food`.
- [ ] Fasting timer accurately calculates remaining time across device sleep/reboot.
- [ ] Fasting completion notification fires accurately at the scheduled minute.
- [ ] All user-facing text is strictly in English via `AppStrings`.
