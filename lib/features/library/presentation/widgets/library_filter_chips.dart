import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_providers.dart';
import 'package:novel_translator_mobile/features/library/presentation/widgets/library_search.dart';

class LibraryFilterChips extends StatelessWidget {
  const LibraryFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final LibraryStatus selected;
  final ValueChanged<LibraryStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final status in LibraryStatus.values) ...[
            _Chip(
              status: status,
              selected: status == selected,
              onTap: () => onSelected(status),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _Chip extends ConsumerWidget {
  const _Chip({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final LibraryStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync = ref.watch(libraryStatusCountProvider(status));
    final count = countAsync.value;

    final Color background = selected ? const Color(0xFF2E3A2F) : Colors.white;
    final Color foreground = selected ? Colors.white : AppColors.muted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF2E3A2F) : LibrarySearch.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              status.label,
              style: TextStyle(
                fontSize: AppFontSizes.body,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : Colors.black87,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 1,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : const Color(0xFFEDEAdD),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: AppFontSizes.subText,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
