import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';

const Map<NovelSortBy, String> _sortLabels = {
  NovelSortBy.lastUpdatedAt: 'last updated',
  NovelSortBy.publishedAt: 'published',
  NovelSortBy.title: 'title',
  NovelSortBy.characterCount: 'character count',
};

class BrowseResultBar extends StatelessWidget {
  const BrowseResultBar({
    super.key,
    required this.count,
    this.sortBy,
    this.sortOrder,
    this.onSortSelected,
    this.onToggleOrder,
  });

  final String count;
  final NovelSortBy? sortBy;
  final NovelSortOrder? sortOrder;
  final ValueChanged<NovelSortBy>? onSortSelected;
  final VoidCallback? onToggleOrder;

  @override
  Widget build(BuildContext context) {
    final label = sortBy == null ? '' : '${_sortLabels[sortBy]}';

    return Row(
      children: [
        if (count != '')
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                count,
                style: const TextStyle(
                  fontSize: AppFontSizes.body,
                  fontWeight: FontWeight.bold,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.menu_book_rounded,
                size: 15,
                color: AppColors.muted,
              ),
            ],
          ),
        const Spacer(),
        PopupMenuButton<NovelSortBy>(
          initialValue: sortBy,
          onSelected: onSortSelected,
          position: PopupMenuPosition.under,
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          itemBuilder: (context) => [
            for (final entry in _sortLabels.entries)
              PopupMenuItem<NovelSortBy>(
                value: entry.key,
                child: Row(
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: entry.key == sortBy
                          ? AppColors.sage
                          : Colors.transparent,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: AppFontSizes.body,
                        fontWeight: FontWeight.w600,
                        color: entry.key == sortBy
                            ? AppColors.deepgreen
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                Text(
                  label,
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
        const SizedBox(width: 2),
        InkWell(
          onTap: onToggleOrder,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              sortOrder == NovelSortOrder.asc
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 18,
              color: AppColors.deepgreen,
            ),
          ),
        ),
      ],
    );
  }
}
