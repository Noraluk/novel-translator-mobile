import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_controller.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_providers.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Branch index of the Library tab (see [_items] and the router branches).
  static const int _libraryBranchIndex = 1;

  static const List<AppBottomNavItem> _items = [
    AppBottomNavItem(icon: Icons.home_outlined, label: 'Home'),
    AppBottomNavItem(icon: Icons.auto_stories_outlined, label: 'Library'),
    AppBottomNavItem(icon: Icons.explore_outlined, label: 'Browse'),
    AppBottomNavItem(icon: Icons.person_outline, label: 'Profile'),
  ];

  void _onTap(WidgetRef ref, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );

    // Re-fetch the library whenever its tab is selected so returning to it
    // never shows stale data. The tab keeps state alive (indexedStack), so
    // without this it would not re-call the API on its own.
    if (index == _libraryBranchIndex) {
      ref.read(libraryControllerProvider.notifier).refresh();
      ref.invalidate(libraryStatusCountProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        children: [
          navigationShell,
          Align(
            alignment: Alignment.bottomCenter,
            child: AppBottomNav(
              items: _items,
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => _onTap(ref, index),
            ),
          ),
        ],
      ),
    );
  }
}
