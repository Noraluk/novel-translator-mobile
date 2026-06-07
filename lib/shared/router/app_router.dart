import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';

import 'app_routes.dart';

/// App-wide [GoRouter], exposed as a provider so routes can react to auth /
/// other Riverpod state as the app grows.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.onboardingName,
        builder: (context, state) => const OnboardingScreen(),
      ),
    ],
  );
});
