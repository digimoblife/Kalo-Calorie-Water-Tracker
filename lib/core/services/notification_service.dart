import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:kalo_app/core/constants/app_strings.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const int idBreakfast = 101;
  static const int idLunch = 102;
  static const int idDinner = 103;
  static const int idStreak = 104;

  static const String channelMealsId = 'meal_reminders';
  static const String channelMealsName = 'Meal Reminders';

  static const String channelStreakId = 'streak_alerts';
  static const String channelStreakName = 'Streak Alerts';

  Function(String? payload)? onNotificationClick;

  Future<void> init({Function(String? payload)? onSelectNotification}) async {
    onNotificationClick = onSelectNotification;

    try {
      // 1. Initialize Timezones
      tz.initializeTimeZones();
      final timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      debugPrint('Error initializing timezone: $e');
    }

    // 2. Android Initialization Settings
    const androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');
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
    Importance importance = Importance.high,
    Priority priority = Priority.high,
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
      importance: importance,
      priority: priority,
      icon: '@mipmap/launcher_icon',
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexact,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Daily recurring
      payload: payload,
    );
  }

  Future<void> scheduleMealReminders({
    int breakfastHour = 8,
    int breakfastMinute = 0,
    int lunchHour = 12,
    int lunchMinute = 30,
    int dinnerHour = 19,
    int dinnerMinute = 0,
  }) async {
    // 1. Breakfast
    await scheduleDailyNotification(
      id: idBreakfast,
      channelId: channelMealsId,
      channelName: channelMealsName,
      title: AppStrings.notifBreakfastTitle,
      body: AppStrings.notifBreakfastBody,
      hour: breakfastHour,
      minute: breakfastMinute,
      payload: '/add-food?mealType=breakfast',
    );

    // 2. Lunch
    await scheduleDailyNotification(
      id: idLunch,
      channelId: channelMealsId,
      channelName: channelMealsName,
      title: AppStrings.notifLunchTitle,
      body: AppStrings.notifLunchBody,
      hour: lunchHour,
      minute: lunchMinute,
      payload: '/add-food?mealType=lunch',
    );

    // 3. Dinner
    await scheduleDailyNotification(
      id: idDinner,
      channelId: channelMealsId,
      channelName: channelMealsName,
      title: AppStrings.notifDinnerTitle,
      body: AppStrings.notifDinnerBody,
      hour: dinnerHour,
      minute: dinnerMinute,
      payload: '/add-food?mealType=dinner',
    );
  }

  Future<void> scheduleStreakAlert({
    int hour = 20,
    int minute = 45,
  }) async {
    await scheduleDailyNotification(
      id: idStreak,
      channelId: channelStreakId,
      channelName: channelStreakName,
      title: AppStrings.notifStreakTitle,
      body: AppStrings.notifStreakBody,
      hour: hour,
      minute: minute,
      importance: Importance.max,
      priority: Priority.high,
      payload: '/add-food',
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
