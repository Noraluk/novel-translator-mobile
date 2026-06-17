import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/section_header.dart';

class _NewChapterNovel {
  const _NewChapterNovel({
    required this.title,
    required this.chapter,
    required this.updatedAgo,
    required this.unread,
    required this.color,
    required this.icon,
  });

  final String title;
  final int chapter;
  final String updatedAgo;
  final int unread;
  final Color color;
  final IconData icon;
}

class NewChapter extends ConsumerWidget {
  const NewChapter({super.key});

  static const List<_NewChapterNovel> _novels = [
    _NewChapterNovel(
      title: 'Heavenly Demon Sect',
      chapter: 721,
      updatedAgo: '12 min ago',
      unread: 3,
      color: Color(0xFFE9B7B7),
      icon: Icons.album_outlined,
    ),
    _NewChapterNovel(
      title: 'Tower of a Thousand Floors',
      chapter: 199,
      updatedAgo: '38 min ago',
      unread: 1,
      color: Color(0xFFA9DBC6),
      icon: Icons.auto_awesome,
    ),
    _NewChapterNovel(
      title: 'Demon Lord\'s Contract',
      chapter: 55,
      updatedAgo: '2 hr ago',
      unread: 5,
      color: Color(0xFFB8BEEA),
      icon: Icons.auto_awesome,
    ),
    _NewChapterNovel(
      title: 'The Last Alchemist',
      chapter: 89,
      updatedAgo: '5 hr ago',
      unread: 2,
      color: Color(0xFFB9DCF0),
      icon: Icons.auto_awesome,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'New chapters',
          subtitle: 'Fresh from your follows',
          onSeeAll: () {},
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 270,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: _novels.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) =>
                _NewChapterCard(novel: _novels[index]),
          ),
        ),
      ],
    );
  }
}

class _NewChapterCard extends StatelessWidget {
  const _NewChapterCard({required this.novel});

  final _NewChapterNovel novel;

  @override
  Widget build(BuildContext context) {
    final bool darkCover = novel.color.computeLuminance() < 0.5;
    final Color iconColor = (darkCover ? Colors.white : Colors.black)
        .withValues(alpha: 0.18);

    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 190,
                decoration: BoxDecoration(
                  color: novel.color,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Icon(novel.icon, size: 88, color: iconColor),
              ),
              const Positioned(top: 10, left: 10, child: _NewBadge()),
              Positioned(
                top: 10,
                right: 10,
                child: _UnreadBadge(count: novel.unread),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            novel.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: AppFontSizes.serifDetailTitle,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ch. ${novel.chapter}',
            style: const TextStyle(
              fontSize: AppFontSizes.body,
              fontWeight: FontWeight.bold,
              color: AppColors.deepgreen,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            novel.updatedAgo,
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _NewBadge extends StatelessWidget {
  const _NewBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6B84B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'NEW',
        style: TextStyle(
          color: Colors.white,
          fontSize: AppFontSizes.badge,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.sage,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: AppFontSizes.caption,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
