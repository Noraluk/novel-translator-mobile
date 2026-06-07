import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';

class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    required this.count,
    required this.current,
    this.color = AppColors.sage,
    super.key,
  });

  final int count;
  final int current;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final active = color;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            margin: const EdgeInsets.only(right: 6),
            height: 6,
            width: i == current ? 22 : 12,
            decoration: BoxDecoration(
              color: i == current ? active : active.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
