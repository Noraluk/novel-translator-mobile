import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/features/onboarding/presentation/widgets/onboarding_auth_sheet.dart';
import 'package:novel_translator_mobile/features/onboarding/presentation/widgets/onboarding_detail.dart';
import 'package:novel_translator_mobile/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    OnboardingDetailData(
      image: 'assets/images/worldwide.png',
      primaryText: 'DISCOVER',
      secondaryText1: '40,000 worlds,',
      secondaryText2: 'one library.',
      description:
          'Cultivation, isekai, fantasy & romance — gently translated for you.',
    ),
    OnboardingDetailData(
      image: 'assets/images/track-progress.png',
      primaryText: 'STAY ON TRACK',
      secondaryText1: 'Never lose',
      secondaryText2: 'your page.',
      description:
          'Your chapter & progress sync across every device, automatically.',
    ),
    OnboardingDetailData(
      image: 'assets/images/offline.png',
      primaryText: 'Anywhere',
      secondaryText1: 'Read offline,',
      secondaryText2: 'on the go.',
      description:
          'Download chapters and read on the train, the plane, or under a blanket.',
    ),
  ];

  bool get _isLastPage => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLastPage) {
      OnboardingAuthSheet.show(
        context,
        onStartReading: () => context.go(AppRoutes.home),
      );
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OnboardingPageIndicator(count: _pages.length, current: _page),
                  if (!_isLastPage)
                    TextButton(
                      onPressed: () => _controller.animateToPage(
                        _pages.length - 1,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.muted,
                      ),
                      child: const Text('Skip'),
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                // Swipe navigation is disabled; advance via Next / Skip only.
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _page = i),
                children: [for (final p in _pages) OnboardingDetail(data: p)],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sage,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_isLastPage ? 'Get Started' : 'Next'),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
