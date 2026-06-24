import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/section_header.dart';

class _TrendingNovel {
  const _TrendingNovel({
    required this.title,
    required this.rating,
    required this.views,
    required this.color,
    required this.icon,
  });

  final String title;
  final double rating;
  final String views;
  final Color color;
  final IconData icon;
}

class TrendingToday extends ConsumerWidget {
  const TrendingToday({super.key});

  static const List<_TrendingNovel> _novels = [
    _TrendingNovel(
      title: 'Martial God of the Nine Realms',
      rating: 4.6,
      views: '3.4M',
      color: Color(0xFFEAD37A),
      icon: Icons.change_history_rounded,
    ),
    _TrendingNovel(
      title: 'Demon King Reborn',
      rating: 4.9,
      views: '1.8M',
      color: AppColors.deepgreen,
      icon: Icons.change_history_rounded,
    ),
    _TrendingNovel(
      title: 'The Last Alchemist',
      rating: 4.7,
      views: '512K',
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
          title: 'Trending today',
          subtitle: 'Synced from 8 crawler sources',
          onSeeAll: () {},
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: _novels.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) =>
                _TrendingCard(novel: _novels[index], rank: index + 1),
          ),
        ),
      ],
    );
  }
}

class _TrendingCard extends StatelessWidget {
  const _TrendingCard({required this.novel, required this.rank});

  final _TrendingNovel novel;
  final int rank;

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
              Positioned(top: 10, left: 10, child: _RankBadge(rank: rank)),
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
          Row(
            children: [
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
                '  ·  ${novel.views}',
                style: const TextStyle(
                  fontSize: AppFontSizes.caption,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF4A4636),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 11)),
          const SizedBox(width: 4),
          Text(
            '#$rank',
            style: const TextStyle(
              color: Colors.white,
              fontSize: AppFontSizes.subText,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
