# 🧪 QA & Verification Test Matrix — Phase 3

**Purpose:** Comprehensive test checklist for autonomous agents and engineers before finalizing Phase 3.

---

## 1. 📱 Android Home Screen Widget Test Matrix

| # | Test Scenario | Action | Expected Outcome | Pass/Fail |
|---|---|---|---|---|
| **W1** | Small Widget Placement (2x2) | Drag Kalo. Small Widget to home screen | Displays remaining calories and streak flame 🔥 | [ ] |
| **W2** | Medium Widget Placement (4x2) | Drag Kalo. Medium Widget to home screen | Displays full breakdown (Remaining, Consumed, Burned) and water bar | [ ] |
| **W3** | Realtime Sync on Food Log | Log 400 kcal food in app | Widget remaining calories decreases by 400 immediately | [ ] |
| **W4** | Realtime Sync on Water Log | Log 500 ml water in app | Water progress in medium widget updates immediately | [ ] |
| **W5** | Quick-Add Deep Link | Tap "+" or "Quick Add" on widget | App launches directly to `/add-food` route | [ ] |

---

## 2. ⏰ Intermittent Fasting (IF) Timer Test Matrix

| # | Test Scenario | Action | Expected Outcome | Pass/Fail |
|---|---|---|---|---|
| **F1** | Start Fasting (16:8) | Select 16:8 and tap "Start Fasting" | Circular ring animates; countdown timer shows 15:59:59 and counts down every second | [ ] |
| **F2** | App Restart Persistence | Kill app and reopen | Timer maintains exact elapsed time based on saved start timestamp | [ ] |
| **F3** | End Fast Early | Tap "End Fasting" while fast is incomplete | Confirmation dialog `AppStrings.confirmEndFastTitle` appears; fast cancels on confirmation | [ ] |
| **F4** | Fasting Goal Reached | Time remaining hits 00:00:00 | Ring turns green/gold; displays "Goal Reached! Eating Window Open 🎉" | [ ] |
| **F5** | Goal Notification | Wait for / simulate fasting completion minute | Notification `notifFastingGoalReachedTitle` appears in tray; tapping navigates to `/fasting` | [ ] |
| **F6** | Switch Protocol | Change from 16:8 to 18:6 | Target hours recalculates dynamically without resetting start time | [ ] |

---

## 3. 🌐 Automated Quality Checks

```bash
# 1. Static Analysis (Must produce 0 errors/warnings)
flutter analyze

# 2. Automated Tests
flutter test

# 3. Check for any non-English strings in newly created files
grep -rn "AppStrings" lib/features/fasting/
grep -rn "AppStrings" lib/core/services/home_widget_service.dart
```
