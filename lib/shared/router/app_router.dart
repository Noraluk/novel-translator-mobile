import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/features/auth/presentation/providers/auth_controller.dart';
import 'package:novel_translator_mobile/features/auth/presentation/screens/auth_loading_screen.dart';
import 'package:novel_translator_mobile/features/home/presentation/screens/new_chapters_screen.dart';
import 'package:novel_translator_mobile/features/home/presentation/screens/recently_added_screen.dart';
import 'package:novel_translator_mobile/features/browse/presentation/screens/browse_screen.dart';
import 'package:novel_translator_mobile/features/home/presentation/screens/home_screen.dart';
import 'package:novel_translator_mobile/features/library/presentation/screens/library_screen.dart';
import 'package:novel_translator_mobile/features/novel/presentation/screens/novel_detail_screen.dart';
import 'package:novel_translator_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:novel_translator_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:novel_translator_mobile/features/reader/presentation/screens/reader_screen.dart';
import 'package:novel_translator_mobile/shared/widgets/main_shell.dart';

import 'app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);
  final isGuest = ref.watch(guestModeProvider);

  return GoRouter(
    initialLocation: AppRoutes.authLoading,
    redirect: (context, state) {
      final isAuthLoading = state.matchedLocation == AppRoutes.authLoading;
      final isOnboarding = state.matchedLocation == AppRoutes.onboarding;
      final user = authState.hasValue ? authState.value : null;
      final isSignedOut = authState.hasValue && user == null;

      if (isAuthLoading) {
        if (authState.isLoading) return null;
        return user == null ? AppRoutes.onboarding : AppRoutes.home;
      }

      if (isSignedOut && !isGuest && !isOnboarding) {
        return AppRoutes.onboarding;
      }

      if (isOnboarding && user != null) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.authLoading,
        name: AppRoutes.authLoadingName,
        builder: (context, state) => const AuthLoadingScreen(),
      ),

      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.onboardingName,
        builder: (context, state) => const OnboardingScreen(),
      ),

      GoRoute(
        path: AppRoutes.newChapters,
        name: AppRoutes.newChaptersName,
        builder: (context, state) => const NewChaptersScreen(),
      ),

      GoRoute(
        path: AppRoutes.recentlyAdded,
        name: AppRoutes.recentlyAddedName,
        builder: (context, state) => const RecentlyAddedScreen(),
      ),

      GoRoute(
        path: AppRoutes.novelDetail,
        name: AppRoutes.novelDetailName,
        builder: (context, state) {
          final args = state.extra is NovelDetailArgs
              ? state.extra! as NovelDetailArgs
              : null;
          return NovelDetailScreen(
            novelId: state.pathParameters['id']!,
            language:
                args?.language ??
                (state.extra is String ? state.extra! as String : ''),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.reader,
        name: AppRoutes.readerName,
        builder: (context, state) {
          final args = state.extra is ReaderArgs
              ? state.extra! as ReaderArgs
              : const ReaderArgs();
          return ReaderScreen(
            novelId: state.pathParameters['id']!,
            episodeIndex:
                int.tryParse(state.pathParameters['episode'] ?? '0') ?? 0,
            totalChapters: args.totalChapters,
            language: args.language,
            initialParagraphIndex: args.initialParagraphIndex,
            initialScrollRatio: args.initialScrollRatio,
            initialIsFavourite: args.initialIsFavourite,
          );
        },
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: AppRoutes.homeName,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                name: AppRoutes.libraryName,
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.browse,
                name: AppRoutes.browseName,
                builder: (context, state) => const BrowseScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
