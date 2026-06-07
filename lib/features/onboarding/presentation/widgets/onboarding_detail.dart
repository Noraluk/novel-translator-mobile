import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';

class OnboardingDetailData {
  const OnboardingDetailData({
    required this.image,
    required this.primaryText,
    required this.secondaryText1,
    required this.secondaryText2,
    required this.description,
  });

  final String image;
  final String primaryText;
  final String secondaryText1;
  final String secondaryText2;
  final String description;
}

class OnboardingDetail extends StatelessWidget {
  const OnboardingDetail({required this.data, super.key});

  final OnboardingDetailData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Spacer(flex: 2),
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.asset(
            data.image,
            width: double.infinity,
            fit: BoxFit.contain,
          ),
        ),
        const Spacer(flex: 2),
        Text(
          data.primaryText.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.sage,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          data.secondaryText1,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          data.secondaryText2,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            data.description,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
        ),
        const Spacer(flex: 3),
      ],
    );
  }
}
