import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:kalo_app/core/constants/app_strings.dart';
import 'package:kalo_app/core/router/route_names.dart';
import 'package:kalo_app/features/auth/presentation/login_page.dart';
import 'package:kalo_app/features/auth/presentation/onboarding_page.dart';
import 'package:kalo_app/features/home/presentation/home_page.dart';
import 'package:kalo_app/features/history/presentation/history_page.dart';
import 'package:kalo_app/features/profile/presentation/profile_page.dart';
import 'package:kalo_app/features/recap/presentation/monthly_recap_page.dart';
import 'package:kalo_app/features/logging/presentation/add_food_page.dart';
import 'package:kalo_app/features/weight/presentation/weight_page.dart';
import 'package:kalo_app/features/logging/presentation/create_food_page.dart';

/// Helper to refresh GoRouter when Supabase auth state changes
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// Cache for onboarding status to prevent unnecessary network queries during route transitions
bool? _cachedOnboardingComplete;
String? _cachedUserId;

void markOnboardingComplete() {
  _cachedOnboardingComplete = true;
}

final routerProvider = Provider<GoRouter>((ref) {
  final supabase = Supabase.instance.client;

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    refreshListenable: GoRouterRefreshStream(supabase.auth.onAuthStateChange),
    redirect: (BuildContext context, GoRouterState state) async {
      final session = supabase.auth.currentSession;
      final location = state.matchedLocation;
      final isLoggingIn = location == AppRoutes.login;
      final isOnboarding = location == AppRoutes.onboarding;

      // 1. Not Authenticated -> Redirect to Login
      if (session == null) {
        _cachedOnboardingComplete = null;
        _cachedUserId = null;
        return isLoggingIn ? null : AppRoutes.login;
      }

      // 2. Authenticated -> Check Profile / Onboarding Completeness
      final currentUserId = session.user.id;
      if (_cachedUserId != currentUserId || _cachedOnboardingComplete == null) {
        try {
          final profileData = await supabase
              .from('profiles')
              .select('height')
              .eq('id', currentUserId)
              .maybeSingle();

          _cachedUserId = currentUserId;
          _cachedOnboardingComplete =
              profileData != null && profileData['height'] != null;
        } catch (_) {
          // If error occurs, do not block user completely; allow onboarding check
          _cachedOnboardingComplete = false;
        }
      }

      final hasCompletedOnboarding = _cachedOnboardingComplete ?? false;

      if (!hasCompletedOnboarding) {
        return isOnboarding ? null : AppRoutes.onboarding;
      }

      // 3. Authenticated & Onboarding Complete: Don't allow access to login or onboarding
      if (isLoggingIn || isOnboarding) {
        return AppRoutes.home;
      }

      // 4. Default: No redirect
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: AppRouteNames.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRouteNames.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.addFood,
        name: AppRouteNames.addFood,
        builder: (context, state) {
          final mealType = state.uri.queryParameters['mealType'];
          return AddFoodPage(initialMealType: mealType);
        },
      ),
      GoRoute(
        path: AppRoutes.createFood,
        name: AppRouteNames.createFood,
        builder: (context, state) => const CreateFoodPage(),
      ),
      GoRoute(
        path: AppRoutes.history,
        name: AppRouteNames.history,
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: AppRouteNames.profile,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.recap,
        name: AppRouteNames.recap,
        builder: (context, state) => const MonthlyRecapPage(),
      ),
      GoRoute(
        path: AppRoutes.weight,
        name: AppRouteNames.weight,
        builder: (context, state) => const WeightPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.pageNotFound),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const Gap(16),
              const Text(
                AppStrings.pageNotFound,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Gap(8),
              const Text(
                AppStrings.pageNotFoundDesc,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const Gap(24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                onPressed: () => context.go(AppRoutes.home),
                child: const Text(AppStrings.backToHome),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});
