import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/shared/widgets/skeleton.dart';

class BrowseListSkeleton extends StatelessWidget {
  const BrowseListSkeleton({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView.separated(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, _) => const _CardSkeleton(),
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 84, height: 156, radius: 12),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: double.infinity, height: 15),
                const SizedBox(height: 8),
                const SkeletonBox(width: 120, height: 15),
                const SizedBox(height: 14),
                const SkeletonBox(width: 90, height: 11),
                const SizedBox(height: 14),
                Row(
                  children: const [
                    SkeletonBox(width: 56, height: 22, radius: 8),
                    SizedBox(width: 6),
                    SkeletonBox(width: 56, height: 22, radius: 8),
                  ],
                ),
                const SizedBox(height: 14),
                const SkeletonBox(width: double.infinity, height: 11),
                const SizedBox(height: 6),
                const SkeletonBox(width: 160, height: 11),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    SkeletonBox(width: 70, height: 12),
                    SkeletonBox(width: 90, height: 12),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
