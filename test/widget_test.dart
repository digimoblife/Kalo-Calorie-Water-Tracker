import 'package:flutter_test/flutter_test.dart';
import 'package:kalo_app/core/constants/app_strings.dart';
import 'package:kalo_app/core/router/route_names.dart';

void main() {
  group('Phase 1 Contracts & Routes Test', () {
    test('AppRoutes definitions are correct', () {
      expect(AppRoutes.home, '/');
      expect(AppRoutes.login, '/login');
      expect(AppRoutes.onboarding, '/onboarding');
      expect(AppRoutes.addFood, '/add-food');
      expect(AppRoutes.createFood, '/create-food');
      expect(AppRoutes.history, '/history');
      expect(AppRoutes.profile, '/profile');
      expect(AppRoutes.recap, '/recap');
    });

    test('AppStrings contains Phase 1 English notification texts', () {
      expect(AppStrings.notifications, 'Notifications');
      expect(AppStrings.enableNotifications, 'Enable Notifications');
      expect(AppStrings.notifBreakfastTitle, "What's for breakfast? 🍳");
      expect(AppStrings.notifLunchTitle, "Lunch break time! 🥗");
      expect(AppStrings.notifDinnerTitle, "Dinner is served! 🍲");
      expect(AppStrings.notifStreakTitle, "Don't lose your streak! 🔥");
    });
  });
}
