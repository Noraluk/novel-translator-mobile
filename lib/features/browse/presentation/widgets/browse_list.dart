import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';

class _BrowseNovel {
  const _BrowseNovel({
    required this.title,
    required this.author,
    required this.source,
    required this.tags,
    required this.ongoing,
    required this.rating,
    required this.views,
    required this.color,
    required this.icon,
  });

  final String title;
  final String author;
  final String source;
  final List<String> tags;
  final bool ongoing;
  final double rating;
  final String views;
  final Color color;
  final IconData icon;
}

class BrowseList extends ConsumerWidget {
  const BrowseList({super.key});

  static const List<_BrowseNovel> _novels = [
    _BrowseNovel(
      title:
          "The Archmage's Revenge sssssssssssssssssssssssssssssssssssssssssss",
      author: 'Mira Voss',
      source: 'RoyalRoad',
      tags: ['Action', 'Fantasy', 'Romance'],
      ongoing: true,
      rating: 4.7,
      views: '512K',
      color: Color(0xFFB9DCF0),
      icon: Icons.auto_awesome,
    ),
    _BrowseNovel(
      title: 'Demon King Reborn',
      author: 'Akira Sato',
      source: 'Syosetu',
      tags: ['Action', 'Dark Fantasy'],
      ongoing: false,
      rating: 4.9,
      views: '1.8M',
      color: AppColors.deepgreen,
      icon: Icons.change_history_rounded,
    ),
    _BrowseNovel(
      title: "The Manipulator's Daughter",
      author: 'Hoshikawa Renji',
      source: 'Kakuyomu',
      tags: ['Romance', 'Fantasy', 'Isekai'],
      ongoing: true,
      rating: 4.8,
      views: '842K',
      color: AppColors.sage,
      icon: Icons.brightness_1_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: _novels.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) => _BrowseCard(novel: _novels[index]),
    );
  }
}

class _BrowseCard extends StatefulWidget {
  const _BrowseCard({required this.novel});

  final _BrowseNovel novel;

  @override
  State<_BrowseCard> createState() => _BrowseCardState();
}

class _BrowseCardState extends State<_BrowseCard> {
  bool _isFav = false;

  @override
  Widget build(BuildContext context) {
    final novel = widget.novel;
    final bool darkCover = novel.color.computeLuminance() < 0.5;
    final Color iconColor = (darkCover ? Colors.white : Colors.black)
        .withValues(alpha: 0.18);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 84,
              constraints: const BoxConstraints(minHeight: 116),
              decoration: BoxDecoration(
                color: novel.color,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromARGB(25, 0, 0, 0),
                    blurRadius: 8,
                    offset: Offset(6, 7),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(novel.icon, size: 48, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          novel.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          _isFav
                              ? Icons.favorite
                              : Icons.favorite_border_rounded,
                          size: 20,
                          color: const Color(0xFFE38B98),
                        ),
                        onPressed: () {
                          setState(() => _isFav = !_isFav);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${novel.author}  ·  ${novel.source}',
                    style: const TextStyle(
                      fontSize: AppFontSizes.caption,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tag in novel.tags) _TagChip(label: tag),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _StatusLabel(ongoing: novel.ongoing),
                      const Spacer(),
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: Color(0xFFE6B84B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        novel.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: AppFontSizes.caption,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        '  ${novel.views}',
                        style: const TextStyle(
                          fontSize: AppFontSizes.caption,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.sage.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: AppFontSizes.subText,
          fontWeight: FontWeight.w600,
          color: AppColors.deepgreen,
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.ongoing});

  final bool ongoing;

  @override
  Widget build(BuildContext context) {
    final Color color = ongoing ? AppColors.sage : const Color(0xFF8B7BC7);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          ongoing ? 'Ongoing' : 'Completed',
          style: TextStyle(
            fontSize: AppFontSizes.caption,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
