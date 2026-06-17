import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_genre_filter.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_list.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_result_bar.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_search.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:novel_translator_mobile/shared/widgets/app_screen.dart';

class BrowseScreen extends ConsumerWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScreen(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BrowseSearch(),
                SizedBox(height: 16),
                BrowseResultBar(count: '40,128'),
                SizedBox(height: 14),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                16 + AppBottomNav.clearance,
              ),
              child: BrowseList(),
            ),
          ),
        ],
      ),
    );
  }
}
