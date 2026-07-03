import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_controller.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_provider.dart';
import 'package:novel_translator_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_controller.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_providers.dart';
import 'package:novel_translator_mobile/features/profile/presentation/providers/profile_providers.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  /// Branch index of the Home tab (see [_items] and the router branches).
  static const int _homeBranchIndex = 0;

  /// Branch index of the Library tab (see [_items] and the router branches).
  static const int _libraryBranchIndex = 1;
  static const int _browseBranchIndex = 2;
  static const int _profileBranchIndex = 3;

  static const List<AppBottomNavItem> _items = [
    AppBottomNavItem(icon: Icons.home_outlined, label: 'Home'),
    AppBottomNavItem(icon: Icons.auto_stories_outlined, label: 'Library'),
    AppBottomNavItem(icon: Icons.explore_outlined, label: 'Browse'),
    AppBottomNavItem(icon: Icons.person_outline, label: 'Profile'),
  ];

  GoRouter? _router;
  bool _shellRouteWasCurrent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final router = GoRouter.of(context);
    if (_router == router) return;

    _router?.routerDelegate.removeListener(_handleRouteChange);
    _router = router;
    _router?.routerDelegate.addListener(_handleRouteChange);
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_handleRouteChange);
    super.dispose();
  }

  void _handleRouteChange() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final shellIsCurrent = ModalRoute.of(context)?.isCurrent ?? false;

      if (shellIsCurrent && !_shellRouteWasCurrent) {
        _refreshBranch(widget.navigationShell.currentIndex);
      }

      _shellRouteWasCurrent = shellIsCurrent;
    });
  }

  void _refreshBranch(int index) {
    switch (index) {
      case _homeBranchIndex:
        _refreshHomeFeeds();
        return;
      case _libraryBranchIndex:
        _refreshLibrary();
        return;
      case _browseBranchIndex:
        _refreshBrowse();
        return;
      case _profileBranchIndex:
        ref.invalidate(profileProvider);
        return;
    }
  }

  void _refreshHomeFeeds() {
    ref
      ..invalidate(continueReadingProvider)
      ..invalidate(newChaptersProvider)
      ..invalidate(recentlyAddedProvider);
  }

  void _refreshLibrary() {
    ref.read(libraryControllerProvider.notifier).refresh();
    for (final status in LibraryStatus.values) {
      ref.invalidate(libraryStatusCountProvider(status));
    }
  }

  void _refreshBrowse() {
    ref.read(browseControllerProvider.notifier).refresh();
    ref
      ..invalidate(genresProvider)
      ..invalidate(novelStatusesProvider)
      ..invalidate(novelSourcesProvider);
  }

  void _onTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );

    _refreshBranch(index);
    _shellRouteWasCurrent = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          widget.navigationShell,
          Align(
            alignment: Alignment.bottomCenter,
            child: AppBottomNav(
              items: _items,
              currentIndex: widget.navigationShell.currentIndex,
              onTap: _onTap,
            ),
          ),
        ],
      ),
    );
  }
}
