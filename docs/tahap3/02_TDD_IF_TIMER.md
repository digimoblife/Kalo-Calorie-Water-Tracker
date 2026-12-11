# ⏰ Technical Design Document (TDD): Intermittent Fasting (IF) Timer

**Module:** `features/fasting/`  
**Dependencies:** Riverpod, `shared_preferences`, `NotificationService`  

---

## 1. ⏱️ Fasting Protocols & Data Model

```dart
enum FastingProtocol {
  circadian14, // 14:10
  leangains16, // 16:8 (Default)
  fastForward18, // 18:6
  warrior20, // 20:4
  custom,
}

class FastingPlan {
  final FastingProtocol protocol;
  final String title;
  final int fastingHours;
  final int eatingHours;
  final String description;

  const FastingPlan({
    required this.protocol,
    required this.title,
    required this.fastingHours,
    required this.eatingHours,
    required this.description,
  });
}

const kFastingPlans = [
  FastingPlan(
    protocol: FastingProtocol.circadian14,
    title: '14:10 (Circadian)',
    fastingHours: 14,
    eatingHours: 10,
    description: 'Gentle starter protocol for beginners.',
  ),
  FastingPlan(
    protocol: FastingProtocol.leangains16,
    title: '16:8 (Popular)',
    fastingHours: 16,
    eatingHours: 8,
    description: 'The gold standard for daily sustainable fasting.',
  ),
  FastingPlan(
    protocol: FastingProtocol.fastForward18,
    title: '18:6 (Intermediate)',
    fastingHours: 18,
    eatingHours: 6,
    description: 'Enhanced fat burning and autophagy window.',
  ),
  FastingPlan(
    protocol: FastingProtocol.warrior20,
    title: '20:4 (Warrior)',
    fastingHours: 20,
    eatingHours: 4,
    description: 'Intense short eating window.',
  ),
];
```

---

## 2. 🗄️ Fasting State & Storage Engine

```dart
class FastingState {
  final bool isFasting;
  final DateTime? startTime;
  final int targetHours;
  final FastingProtocol protocol;

  const FastingState({
    required this.isFasting,
    this.startTime,
    required this.targetHours,
    required this.protocol,
  });

  Duration get elapsed => isFasting && startTime != null
      ? DateTime.now().difference(startTime!)
      : Duration.zero;

  Duration get remaining {
    if (!isFasting || startTime == null) return Duration.zero;
    final target = startTime!.add(Duration(hours: targetHours));
    final rem = target.difference(DateTime.now());
    return rem.isNegative ? Duration.zero : rem;
  }

  double get progress {
    if (!isFasting || startTime == null) return 0.0;
    final totalSeconds = targetHours * 3600;
    final elapsedSeconds = elapsed.inSeconds;
    return (elapsedSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  bool get isCompleted => isFasting && remaining == Duration.zero;
}
```

---

## 3. 🔔 Notification Service Integration

When a user taps **"Start Fasting"**:
```dart
Future<void> scheduleFastingNotifications(DateTime startTime, int targetHours) async {
  final completionTime = startTime.add(Duration(hours: targetHours));
  
  // Schedule notification when eating window opens
  await NotificationService().scheduleDailyNotification(
    id: 201, // Fasting completion ID
    channelId: 'fasting_alerts',
    channelName: 'Fasting Alerts',
    title: AppStrings.notifFastingGoalReachedTitle,
    body: AppStrings.notifFastingGoalReachedBody,
    hour: completionTime.hour,
    minute: completionTime.minute,
    payload: '/fasting',
  );
}
```

---

## 4. 🎛️ UI & Animation Blueprint

* **CustomPainter Circular Ring:**
  * Animated progress indicator from $0.0 \to 1.0$.
  * Shows countdown digits: `HH:MM:SS Remaining`.
  * Elapsed indicator: `Started at 8:00 PM`.
* **State Actions:**
  * If `isFasting == false`: Big CTA button **"Start Fasting"**.
  * If `isFasting == true`: Secondary button **"End Fasting"** with confirmation dialog.
  * If `isCompleted == true`: Celebratory badge **"Goal Reached! Eating Window Open 🎉"**.
