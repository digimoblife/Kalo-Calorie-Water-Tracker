# 🧪 QA & Verification Test Matrix — Phase 2

**Purpose:** Comprehensive test checklist for autonomous agents and engineers before finalizing Phase 2.

---

## 1. 🏃 Exercise & Net Calories Test Matrix

| # | Test Scenario | Action | Expected Outcome | Pass/Fail |
|---|---|---|---|---|
| **E1** | Log Preset Exercise | Select "Running (Moderate)" for 30 mins | Calorie burn calculated via MET ($8.5 \times \text{kg} \times 0.5$); added to `exercise_logs` | [ ] |
| **E2** | Custom Exercise | Input custom name "Dance Practice", 45 mins, 250 kcal | Saved to `exercise_logs`; displayed under today's exercise list | [ ] |
| **E3** | Net Calories Calculation | Log 1500 kcal food, 300 kcal exercise, target 2000 kcal | Remaining calories = $2000 - 1500 + 300 = 800\text{ kcal}$ | [ ] |
| **E4** | Delete Exercise Log | Delete logged exercise | Remaining calories decreases by deleted burn amount immediately | [ ] |

---

## 2. ⚖️ Weight Tracker Test Matrix

| # | Test Scenario | Action | Expected Outcome | Pass/Fail |
|---|---|---|---|---|
| **W1** | Log Daily Weight | Input 68.5 kg with note "Morning" | Record created in `weight_logs`; current weight in profile updated | [ ] |
| **W2** | Same-Day Overwrite | Log 68.2 kg on the same day | Existing record for today is updated without duplicate row | [ ] |
| **W3** | BMI Calculation | Weight: 70 kg, Height: 175 cm | BMI $= 70 / (1.75^2) \approx 22.86$; Badge displayed as "Normal" | [ ] |
| **W4** | Line Chart Filters | Toggle 7D, 30D, 90D chips | Chart adjusts X and Y bounds dynamically without layout overflow | [ ] |
| **W5** | Single Entry Edge Case | Only 1 weight log exists | Chart displays single dot gracefully without divide-by-zero crash | [ ] |

---

## 3. 🌐 Automated Quality Checks

```bash
# 1. Static Analysis (Must produce 0 errors/warnings)
flutter analyze

# 2. Automated Tests
flutter test

# 3. Check for any non-English strings in newly created files
grep -rn "AppStrings" lib/features/exercise/
grep -rn "AppStrings" lib/features/weight/
```
