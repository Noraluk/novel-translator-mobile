import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/continue_reading.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/heading.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/new_chapter.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/trending_today.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:novel_translator_mobile/shared/widgets/app_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScreen(
      padding: EdgeInsets.zero,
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
                  TrendingToday(),
                  SizedBox(height: 24),
                  NewChapter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
