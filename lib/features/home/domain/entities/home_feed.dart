class ContinueReadingItem {
  const ContinueReadingItem({
    required this.continueChapterLabel,
    required this.continueEpisodeIndex,
    required this.continueEpisodeName,
    required this.lastReadAt,
    required this.nextEpisodeIndex,
    required this.nextEpisodeName,
    required this.novelCoverUrl,
    required this.novelId,
    required this.novelTitle,
    required this.paragraphIndex,
    required this.readingProgressPercent,
    required this.scrollRatio,
    required this.source,
    required this.status,
  });

  final String continueChapterLabel;
  final int continueEpisodeIndex;
  final String continueEpisodeName;
  final String lastReadAt;
  final int? nextEpisodeIndex;
  final String nextEpisodeName;
  final String novelCoverUrl;
  final String novelId;
  final String novelTitle;
  final int? paragraphIndex;
  final double? readingProgressPercent;
  final double? scrollRatio;
  final String source;
  final String status;
}

class NewChaptersFeed {
  const NewChaptersFeed({
    required this.date,
    required this.hasNewChapters,
    required this.items,
    required this.totalNewChapters,
    required this.totalNovelsWithNewChapters,
  });

  final String date;
  final bool hasNewChapters;
  final List<NewChapterNovel> items;
  final int totalNewChapters;
  final int totalNovelsWithNewChapters;
}

class NewChapterNovel {
  const NewChapterNovel({
    required this.latestChapter,
    required this.chapters,
    required this.newChapterCount,
    required this.novelCoverUrl,
    required this.novelId,
    required this.novelTitle,
    required this.source,
    required this.unreadNewChapterCount,
  });

  final LatestChapter latestChapter;
  final List<LatestChapter> chapters;
  final int newChapterCount;
  final String novelCoverUrl;
  final String novelId;
  final String novelTitle;
  final String source;
  final int unreadNewChapterCount;
}

class LatestChapter {
  const LatestChapter({
    required this.chapterIndex,
    required this.chapterLabel,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.detectedAt,
    required this.isRead,
  });

  final int chapterIndex;
  final String chapterLabel;
  final int chapterNumber;
  final String chapterTitle;
  final String detectedAt;
  final bool isRead;
}

class RecentlyAddedFeed {
  const RecentlyAddedFeed({
    required this.date,
    required this.hasCrawledNovels,
    required this.items,
    required this.totalCrawledNovels,
  });

  final String date;
  final bool hasCrawledNovels;
  final List<RecentlyAddedNovel> items;
  final int totalCrawledNovels;
}

class RecentlyAddedNovel {
  const RecentlyAddedNovel({
    required this.novelId,
    required this.authorName,
    required this.characterCount,
    required this.crawledAt,
    required this.episodeCount,
    required this.genre,
    required this.isFavourite,
    required this.language,
    required this.lastContentUpdatedAt,
    required this.novelCoverUrl,
    required this.novelSource,
    required this.novelStatus,
    required this.summary,
    required this.tags,
    required this.title,
  });

  final String novelId;
  final String authorName;
  final int characterCount;
  final String crawledAt;
  final int episodeCount;
  final String genre;
  final bool isFavourite;
  final String language;
  final String lastContentUpdatedAt;
  final String novelCoverUrl;
  final String novelSource;
  final String novelStatus;
  final String summary;
  final List<String> tags;
  final String title;
}
