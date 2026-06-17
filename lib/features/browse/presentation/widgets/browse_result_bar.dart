import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';

class BrowseResultBar extends StatelessWidget {
  const BrowseResultBar({
    super.key,
    required this.count,
    this.sort = 'Trending',
    this.onSort,
  });

  final String count;
  final String sort;
  final VoidCallback? onSort;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: count,
                style: const TextStyle(
                  fontSize: AppFontSizes.displaySubheading,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const TextSpan(
                text: ' novels',
                style: TextStyle(
                  fontSize: AppFontSizes.displaySubheading,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onSort,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                Text(
                  'Sort: $sort',
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
