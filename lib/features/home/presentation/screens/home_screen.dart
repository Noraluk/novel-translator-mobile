import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/continue_reading.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/heading.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/new_chapter.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/recently_added.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:novel_translator_mobile/shared/widgets/app_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Pull-to-refresh refetches every feed on this screen and waits for all of
  /// them so the spinner stays until the data is actually back.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(continueReadingProvider);
    ref.invalidate(newChaptersProvider);
    ref.invalidate(recentlyAddedProvider);
    await Future.wait([
      ref.read(continueReadingProvider.future),
      ref.read(newChaptersProvider.future),
      ref.read(recentlyAddedProvider.future),
    ]).catchError((_) => const <Object?>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScreen(
      padding: EdgeInsets.zero,
      backgroundColor: AppColors.cream,
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _refresh(ref),
              color: AppColors.deepgreen,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + AppBottomNav.clearance,
                ),
                child: const Column(
                  children: [
                    Heading(),
                    SizedBox(height: 16),
                    ContinueReading(),
                    SizedBox(height: 24),
                    NewChapter(),
                    SizedBox(height: 24),
                    RecentlyAdded(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
