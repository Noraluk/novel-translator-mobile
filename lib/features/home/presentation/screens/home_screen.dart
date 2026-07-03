import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/continue_reading.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/heading.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/new_chapter.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/recently_added.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:novel_translator_mobile/shared/widgets/app_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScreen(
      padding: EdgeInsets.zero,
      backgroundColor: AppColors.cream,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Heading(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                16 + AppBottomNav.clearance,
              ),
              child: Column(
                children: [
                  ContinueReading(),
                  SizedBox(height: 24),
                  NewChapter(),
                  SizedBox(height: 24),
                  RecentlyAdded(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
