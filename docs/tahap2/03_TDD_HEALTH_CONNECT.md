# 🩺 Technical Design Document (TDD): Google Health Connect Integration

**Target Package:** `health: ^13.1.2`  
**Platform:** Android (API 26+)  
**Module:** `core/services/health_connect_service.dart`  

---

## 1. 🤖 Android Native Configuration

### 1.1 `android/app/src/main/AndroidManifest.xml`
Google Health Connect requires explicit health data category permissions and a Privacy Policy activity:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <!-- Health Connect Permissions -->
    <uses-permission android:name="android.permission.health.READ_STEPS"/>
    <uses-permission android:name="android.permission.health.READ_ACTIVE_CALORIES_BURNED"/>
    <uses-permission android:name="android.permission.health.READ_TOTAL_CALORIES_BURNED"/>
    <uses-permission android:name="android.permission.health.READ_WEIGHT"/>

    <application ...>
        <!-- Required Health Connect Permission rationale activity declaration -->
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE" />
            </intent-filter>
        </activity>
    </application>
</manifest>
```

---

## 2. 📡 Health Data Types & Synchronization

```dart
import 'package:health/health.dart';

final healthTypes = [
  HealthDataType.STEPS,
  HealthDataType.ACTIVE_ENERGY_BURNED,
  HealthDataType.WEIGHT,
];
```

### 2.1 Sync Engine Implementation Blueprint

```dart
class HealthConnectService {
  final Health _health = Health();

  Future<bool> isAvailable() async {
    return await _health.hasPermissions(healthTypes) ?? false;
  }

  Future<bool> requestPermissions() async {
    await _health.configure();
    return await _health.requestAuthorization(healthTypes);
  }

  Future<int> fetchTodaySteps() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final steps = await _health.getTotalStepsInInterval(midnight, now);
    return steps ?? 0;
  }

  Future<int> fetchTodayActiveCalories() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    final data = await _health.getHealthDataFromTypes(
      types: [HealthDataType.ACTIVE_ENERGY_BURNED],
      startTime: midnight,
      endTime: now,
    );

    double total = 0;
    for (final point in data) {
      final value = point.value;
      if (value is NumericHealthValue) {
        total += value.numericValue.toDouble();
      }
    }
    return total.round();
  }

  Future<double?> fetchLatestWeight() async {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    final data = await _health.getHealthDataFromTypes(
      types: [HealthDataType.WEIGHT],
      startTime: sevenDaysAgo,
      endTime: now,
    );

    if (data.isEmpty) return null;
    data.sort((a, b) => b.dateTo.compareTo(a.dateTo));
    final latest = data.first.value;
    if (latest is NumericHealthValue) {
      return latest.numericValue.toDouble();
    }
    return null;
  }
}
```

---

## 3. 🔄 Auto-Sync & Deduplication Rules
1. Synced workouts are marked with `is_automated: true` in `exercise_logs`.
2. Steps conversion: If no manual walking workout was logged and steps $> 3,000$, calculate equivalent burned calories:
   $$\text{Step Burn (kcal)} = \text{Steps} \times 0.04$$
3. Weight sync: If Health Connect returns a weight logged today that differs from the existing `weight_logs` entry, update the daily entry automatically.
