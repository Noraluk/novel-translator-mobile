import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/shared/widgets/skeleton.dart';

/// Full-screen placeholder shown while the novel detail is loading.
class NovelDetailSkeleton extends StatelessWidget {
  const NovelDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 40, height: 40, shape: BoxShape.circle),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 116, height: 158, radius: 14),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SkeletonBox(width: 80, height: 22, radius: 20),
                      SizedBox(height: 12),
                      SkeletonBox(width: double.infinity, height: 20),
                      SizedBox(height: 8),
                      SkeletonBox(width: 140, height: 20),
                      SizedBox(height: 12),
                      SkeletonBox(width: 100, height: 12),
                      SizedBox(height: 12),
                      SkeletonBox(width: 70, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const SkeletonBox(width: double.infinity, height: 12),
            const SizedBox(height: 8),
            const SkeletonBox(width: double.infinity, height: 12),
            const SizedBox(height: 8),
            const SkeletonBox(width: 200, height: 12),
            const SizedBox(height: 18),
            Row(
              children: const [
                SkeletonBox(width: 72, height: 26, radius: 10),
                SizedBox(width: 8),
                SkeletonBox(width: 72, height: 26, radius: 10),
                SizedBox(width: 8),
                SkeletonBox(width: 72, height: 26, radius: 10),
              ],
            ),
            const SizedBox(height: 28),
            const SkeletonBox(width: 120, height: 20),
            const SizedBox(height: 12),
            const EpisodeListSkeleton(count: 5, shimmer: false),
          ],
        ),
      ),
    );
  }
}

/// Placeholder rows for the episode list. Set [shimmer] to false when it is
/// already nested inside an outer [Shimmer].
class EpisodeListSkeleton extends StatelessWidget {
  const EpisodeListSkeleton({super.key, this.count = 8, this.shimmer = true});

  final int count;
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final list = Column(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i != 0)
            const Divider(height: 1, thickness: 1, color: Color(0x14000000)),
          const _RowSkeleton(),
        ],
      ],
    );
    return shimmer ? Shimmer(child: list) : list;
  }
}

class _RowSkeleton extends StatelessWidget {
  const _RowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 16),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Center(child: SkeletonBox(width: 16, height: 14)),
          ),
          SizedBox(width: 12),
          Expanded(child: SkeletonBox(height: 14)),
          SizedBox(width: 10),
          SkeletonBox(width: 18, height: 18, shape: BoxShape.circle),
        ],
      ),
    );
  }
}
