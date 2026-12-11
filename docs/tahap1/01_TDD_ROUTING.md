# 📐 Technical Design Document (TDD): Routing & Navigation Migration

**Target Framework:** `go_router: ^17.0.1`  
**Target Package:** `kalo_app`  
**Module:** Core Routing Architecture  

---

## 1. 🏗️ Architecture & Core Components

We will create two core files in `lib/core/router/`:
1. `lib/core/router/route_names.dart`: Route names and path constants.
2. `lib/core/router/app_router.dart`: Riverpod provider exposing the configured `GoRouter`.

### 1.1 `route_names.dart` Specification
```dart
class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String addFood = '/add-food';
  static const String createFood = '/create-food';
  static const String history = '/history';
  static const String profile = '/profile';
  static const String recap = '/recap';
}

class AppRouteNames {
  static const String home = 'home';
  static const String login = 'login';
  static const String onboarding = 'onboarding';
  static const String addFood = 'add-food';
  static const String createFood = 'create-food';
  static const String history = 'history';
  static const String profile = 'profile';
  static const String recap = 'recap';
}
```

---

## 2. 🔄 Reactive Authentication & Redirection Strategy

To prevent the classic `go_router` infinite redirect loop bug with asynchronous auth state, use a helper `GoRouterRefreshStream`:

```dart
import 'dart:async';
import 'package:flutter/foundation.dart';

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
```

### 2.1 The Redirection Logic Contract
In `app_router.dart`:
```dart
redirect: (BuildContext context, GoRouterState state) async {
  final session = Supabase.instance.client.auth.currentSession;
  final isLoggingIn = state.matchedLocation == AppRoutes.login;
  final isOnboarding = state.matchedLocation == AppRoutes.onboarding;

  // 1. Not Authenticated -> Force to /login
  if (session == null) {
    return isLoggingIn ? null : AppRoutes.login;
  }

  // 2. Authenticated: Check profile completeness (cached or quick fetch)
  // Check if user has completed onboarding by checking profile 'height'
  final user = session.user;
  final profileData = await Supabase.instance.client
      .from('profiles')
      .select('height')
      .eq('id', user.id)
      .maybeSingle();

  final hasCompletedOnboarding = profileData != null && profileData['height'] != null;

  if (!hasCompletedOnboarding) {
    return isOnboarding ? null : AppRoutes.onboarding;
  }

  // 3. Authenticated & Profile Complete: If trying to access /login or /onboarding, redirect to /home
  if (isLoggingIn || isOnboarding) {
    return AppRoutes.home;
  }

  // 4. Default: allow navigation to requested route
  return null;
}
```

---

## 3. 🗺️ Audit Map: Migration of Existing `Navigator` Calls

The agent must replace each occurrence of `Navigator` with the corresponding `go_router` call:

| File | Line | Current Code | Target Replacement |
|---|---|---|---|
| `lib/features/home/presentation/home_page.dart` | 40 | `Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage()));` | `context.push(AppRoutes.history);` |
| `lib/features/home/presentation/home_page.dart` | 104 | `await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));` | `await context.push(AppRoutes.profile);` |
| `lib/features/home/presentation/home_page.dart` | 141 | `Navigator.pop(context);` (Dismiss recap promo) | `Navigator.pop(context);` *(Kept: pops modal dialog/bottom sheet)* |
| `lib/features/home/presentation/home_page.dart` | 224 | `Navigator.push(context, MaterialPageRoute(builder: (_) => MonthlyRecapPage(...)));` | `context.push(AppRoutes.recap, extra: recapData);` |
| `lib/features/home/presentation/home_page.dart` | 430 | `await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddFoodPage()));` | `await context.push(AppRoutes.addFood);` |
| `lib/features/auth/presentation/onboarding_page.dart` | 102 | `Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));` | `context.go(AppRoutes.home);` |
| `lib/features/profile/presentation/profile_page.dart` | 77 | `Navigator.pop(context);` | `context.pop();` |
| `lib/features/profile/presentation/profile_page.dart` | 192 | `Navigator.pushAndRemoveUntil(..., MaterialPageRoute(builder: (_) => const LoginPage()), ...);` | Simply call `await Supabase.instance.client.auth.signOut();` (Router re-evaluates redirect to `/login` automatically!) |
| `lib/features/logging/presentation/add_food_page.dart` | 81 | `Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateFoodPage()));` | `context.push(AppRoutes.createFood);` |
| `lib/features/logging/presentation/add_food_page.dart` | 130 | `Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateFoodPage()));` | `context.push(AppRoutes.createFood);` |
| `lib/features/logging/presentation/add_food_page.dart` | 207-208 | `Navigator.pop(context); Navigator.pop(context);` | `context.pop(); context.pop();` |
| `lib/features/logging/presentation/create_food_page.dart` | 54-55 | `Navigator.pop(context);` | `context.pop();` |
| `lib/features/water/presentation/water_bottom_sheet.dart` | 31, 67, 182 | `Navigator.pop(context);` | `Navigator.pop(context);` *(Kept: modal bottom sheet dismiss)* |

---

## 4. 🚀 `main.dart` Refactoring

Remove the legacy `AuthGate` widget completely.
Change `MyApp` to consume the router:

```dart
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      routerConfig: router,
    );
  }
}
```
