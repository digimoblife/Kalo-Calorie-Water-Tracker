# 🔔 Technical Design Document (TDD): Native Android & Notification Service

**Target Packages:**
* `flutter_local_notifications: ^18.0.1`
* `timezone: ^0.10.0`
* `flutter_timezone: ^3.0.1`
* `shared_preferences: ^2.5.4` (already installed)

---

## 1. 🤖 Android Native Configuration

### 1.1 `android/app/src/main/AndroidManifest.xml`
The agent must add the following permissions and receiver inside the `<manifest>` tag:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.digimob.kalo_app">

    <uses-permission android:name="android.permission.INTERNET"/> 
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
    
    <!-- Phase 1 Notification Permissions -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.USE_EXACT_ALARM"/>

    <application ...>
        <!-- Required BroadcastReceiver for re-scheduling after device reboot -->
        <receiver 
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>

        <!-- Existing Activity and metadata ... -->
    </application>
</manifest>
```

---

## 2. 📡 Notification Channels Specification

| Channel ID | Channel Name | Description | Importance | Sound | Vibration |
|---|---|---|---|---|---|
| `meal_reminders` | Meal Reminders | Reminders for breakfast, lunch, and dinner | `Importance.high` | Enabled | Enabled |
| `streak_alerts` | Streak Alerts | Urgent reminders to maintain daily logging streak | `Importance.max` | Enabled | Enabled |

---

## 3. 🛠️ Service Architecture: `NotificationService`

Location: `lib/core/services/notification_service.dart`

```dart
import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Function(String? payload)? onNotificationClick;

  Future<void> init({Function(String? payload)? onSelectNotification}) async {
    onNotificationClick = onSelectNotification;

    // 1. Initialize Timezones
    tz.initializeTimeZones();
    final timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    // 2. Android Initialization Settings
    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');
    const initSettings = InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          onNotificationClick?.call(response.payload);
        }
      },
    );
  }

  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final androidPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  Future<void> scheduleDailyNotification({
    required int id,
    required String channelId,
    required String channelName,
    required String title,
    required String body,
    required int hour,
    required int minute,
    String? payload,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If the scheduled time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/launcher_icon',
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Daily recurring
      payload: payload,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }

  Future<String?> getInitialNotificationPayload() async {
    final details =
        await _notificationsPlugin.getNotificationAppLaunchDetails();
    if (details != null && details.didNotificationLaunchApp) {
      return details.notificationResponse?.payload;
    }
    return null;
  }
}
```

---

## 4. 🔗 Deep-Linking Integration with `GoRouter`

In `main.dart` or inside the router initialization:

```dart
// Handle notification payload navigation
NotificationService().init(
  onSelectNotification: (payload) {
    if (payload != null && payload.isNotEmpty) {
      // Direct router navigation
      appRouter.push(payload);
    }
  },
);

// Check if app was launched via notification from terminated state
final initialPayload = await NotificationService().getInitialNotificationPayload();
if (initialPayload != null && initialPayload.isNotEmpty) {
  appRouter.push(initialPayload);
}
```

Payload Mapping Table:
* Breakfast: `/add-food?mealType=breakfast`
* Lunch: `/add-food?mealType=lunch`
* Dinner: `/add-food?mealType=dinner`
* Streak Saver: `/add-food`
