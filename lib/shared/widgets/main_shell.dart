import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<AppBottomNavItem> _items = [
    AppBottomNavItem(icon: Icons.home_outlined, label: 'Home'),
    AppBottomNavItem(icon: Icons.auto_stories_outlined, label: 'Library'),
    AppBottomNavItem(icon: Icons.explore_outlined, label: 'Browse'),
    AppBottomNavItem(icon: Icons.person_outline, label: 'Profile'),
  ];

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          navigationShell,
          Align(
            alignment: Alignment.bottomCenter,
            child: AppBottomNav(
              items: _items,
              currentIndex: navigationShell.currentIndex,
              onTap: _onTap,
            ),
          ),
        ],
      ),
    );
  }
}
