# 🧪 QA & Verification Test Matrix — Phase 1

**Purpose:** Comprehensive test checklist for autonomous agents and engineers before finalizing Phase 1.

---

## 1. 🚦 Routing & Navigation Test Matrix

| # | Test Scenario | Initial State | Action | Expected Outcome | Pass/Fail |
|---|---|---|---|---|---|
| **R1** | Unauthenticated Access | Logged out | Navigate to `/home` or `/history` | Automatically redirected to `/login` | [x] |
| **R2** | Incomplete Profile | Logged in, `height == null` | Open app or navigate to `/home` | Automatically redirected to `/onboarding` | [x] |
| **R3** | Authenticated Flow | Logged in, profile complete | Navigate to `/login` or `/onboarding` | Automatically redirected to `/home` | [x] |
| **R4** | Sign Out Redirection | On `/profile` page | Tap "Sign Out" | Session invalidated, redirected immediately to `/login` | [x] |
| **R5** | Add Food Route | On `/home` | Tap FAB "Log Food" | Navigates to `/add-food` with clean back stack | [x] |
| **R6** | Add Food with Query Param | Any screen | Open URL `/add-food?mealType=dinner` | Navigates to Add Food with "Dinner" preselected | [x] |
| **R7** | 404 Route Handling | Any screen | Open unknown URL `/invalid-path` | Displays Kalo. minimal Error page with "Back to Home" | [x] |
| **R8** | Android Back Button | On `/history` or `/profile` | Press system back button | Returns to `/home` smoothly without closing app | [x] |

---

## 2. 🔔 Notification Scheduler Test Matrix

| # | Test Scenario | Initial State | Action | Expected Outcome | Pass/Fail |
|---|---|---|---|---|---|
| **N1** | Permission Request (Android 13+) | Fresh install / after Onboarding | View permission bottom sheet & tap "Enable" | Android system prompt appears; permission stored | [x] |
| **N2** | Scheduled Meal Reminder | Notifications Enabled | Wait for / simulate scheduled time (08:00, 12:30, 19:00) | Notification pops up in tray with correct icon & title | [x] |
| **N3** | Notification Click (Foreground) | App running in foreground | Tap notification in tray | App navigates to `/add-food?mealType=...` without freeze | [x] |
| **N4** | Notification Click (Background) | App minimized in background | Tap notification in tray | App brought to front, navigates to target route | [x] |
| **N5** | Notification Click (Terminated) | App force closed / killed | Tap notification in tray | App launches directly into the target route | [x] |
| **N6** | Master Toggle Off | Notifications Enabled | Toggle off "Enable Notifications" in Profile | All pending notification alarms cancelled | [x] |
| **N7** | Custom Time Change | Notifications Enabled | Change Breakfast time from 08:00 to 07:30 | Alarm re-scheduled to 07:30 | [x] |
| **N8** | Reboot Resilience | Alarms scheduled | Device reboots | `ScheduledNotificationBootReceiver` triggers, alarms persist | [x] |

---

## 3. 🌐 Language & Code Quality Check

Run these automated verification commands in the project terminal:

```bash
# 1. Static Analysis (Must produce 0 issues)
flutter analyze

# 2. Check for leftover imperative Navigator.push in presentation layer
grep -rn "Navigator.push" lib/features/

# 3. Check for any non-English or hardcoded strings in newly added files
grep -rn "AppStrings" lib/core/router/
grep -rn "AppStrings" lib/core/services/notification_service.dart

# 4. Verify debug build compiles without native gradle issues
flutter build apk --debug
```
