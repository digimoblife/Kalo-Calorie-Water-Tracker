import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kalo_app/core/services/notification_service.dart';

class NotificationSettings {
  final bool enabled;
  final TimeOfDay breakfastTime;
  final TimeOfDay lunchTime;
  final TimeOfDay dinnerTime;
  final bool streakSaverEnabled;
  final TimeOfDay streakSaverTime;

  const NotificationSettings({
    required this.enabled,
    required this.breakfastTime,
    required this.lunchTime,
    required this.dinnerTime,
    required this.streakSaverEnabled,
    required this.streakSaverTime,
  });

  NotificationSettings copyWith({
    bool? enabled,
    TimeOfDay? breakfastTime,
    TimeOfDay? lunchTime,
    TimeOfDay? dinnerTime,
    bool? streakSaverEnabled,
    TimeOfDay? streakSaverTime,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      breakfastTime: breakfastTime ?? this.breakfastTime,
      lunchTime: lunchTime ?? this.lunchTime,
      dinnerTime: dinnerTime ?? this.dinnerTime,
      streakSaverEnabled: streakSaverEnabled ?? this.streakSaverEnabled,
      streakSaverTime: streakSaverTime ?? this.streakSaverTime,
    );
  }
}

class NotificationSettingsNotifier extends Notifier<NotificationSettings> {
  static const String _keyEnabled = 'notif_enabled';
  static const String _keyBreakfast = 'notif_breakfast';
  static const String _keyLunch = 'notif_lunch';
  static const String _keyDinner = 'notif_dinner';
  static const String _keyStreakEnabled = 'notif_streak_enabled';
  static const String _keyStreakTime = 'notif_streak_time';

  @override
  NotificationSettings build() {
    _loadSettings();
    return const NotificationSettings(
      enabled: true,
      breakfastTime: TimeOfDay(hour: 8, minute: 0),
      lunchTime: TimeOfDay(hour: 12, minute: 30),
      dinnerTime: TimeOfDay(hour: 19, minute: 0),
      streakSaverEnabled: true,
      streakSaverTime: TimeOfDay(hour: 20, minute: 45),
    );
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_keyEnabled) ?? true;
    final streakEnabled = prefs.getBool(_keyStreakEnabled) ?? true;

    final breakfast = _parseTime(prefs.getString(_keyBreakfast), 8, 0);
    final lunch = _parseTime(prefs.getString(_keyLunch), 12, 30);
    final dinner = _parseTime(prefs.getString(_keyDinner), 19, 0);
    final streak = _parseTime(prefs.getString(_keyStreakTime), 20, 45);

    state = NotificationSettings(
      enabled: enabled,
      breakfastTime: breakfast,
      lunchTime: lunch,
      dinnerTime: dinner,
      streakSaverEnabled: streakEnabled,
      streakSaverTime: streak,
    );

    if (enabled) {
      await _syncWithService();
    }
  }

  TimeOfDay _parseTime(String? value, int defaultHour, int defaultMinute) {
    if (value == null) return TimeOfDay(hour: defaultHour, minute: defaultMinute);
    final parts = value.split(':');
    if (parts.length != 2) {
      return TimeOfDay(hour: defaultHour, minute: defaultMinute);
    }
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? defaultHour,
      minute: int.tryParse(parts[1]) ?? defaultMinute,
    );
  }

  String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  Future<void> toggleEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, value);
    state = state.copyWith(enabled: value);

    if (value) {
      await NotificationService().requestPermissions();
      await _syncWithService();
    } else {
      await NotificationService().cancelAll();
    }
  }

  Future<void> setBreakfastTime(TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBreakfast, _formatTime(time));
    state = state.copyWith(breakfastTime: time);
    if (state.enabled) await _syncWithService();
  }

  Future<void> setLunchTime(TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLunch, _formatTime(time));
    state = state.copyWith(lunchTime: time);
    if (state.enabled) await _syncWithService();
  }

  Future<void> setDinnerTime(TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDinner, _formatTime(time));
    state = state.copyWith(dinnerTime: time);
    if (state.enabled) await _syncWithService();
  }

  Future<void> toggleStreakSaver(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyStreakEnabled, value);
    state = state.copyWith(streakSaverEnabled: value);
    if (state.enabled) await _syncWithService();
  }

  Future<void> _syncWithService() async {
    final service = NotificationService();
    await service.cancelAll();

    if (!state.enabled) return;

    await service.scheduleMealReminders(
      breakfastHour: state.breakfastTime.hour,
      breakfastMinute: state.breakfastTime.minute,
      lunchHour: state.lunchTime.hour,
      lunchMinute: state.lunchTime.minute,
      dinnerHour: state.dinnerTime.hour,
      dinnerMinute: state.dinnerTime.minute,
    );

    if (state.streakSaverEnabled) {
      await service.scheduleStreakAlert(
        hour: state.streakSaverTime.hour,
        minute: state.streakSaverTime.minute,
      );
    }
  }
}

final notificationSettingsProvider =
    NotifierProvider<NotificationSettingsNotifier, NotificationSettings>(
  NotificationSettingsNotifier.new,
);
