class NovelDetail {
  const NovelDetail({
    required this.novelId,
    required this.novelTitle,
    required this.novelAuthor,
    required this.novelSource,
    required this.genre,
    required this.novelCoverUrl,
    required this.tags,
    required this.summary,
    required this.episodeCount,
    required this.readEpisodeCount,
    required this.popularityScore,
    required this.novelStatus,
    required this.stars,
    required this.language,
  });

  final String novelId;
  final String novelTitle;
  final String novelAuthor;
  final String novelSource;
  final String genre;
  final String novelCoverUrl;
  final List<String> tags;
  final String summary;
  final int episodeCount;
  final int readEpisodeCount;
  final int popularityScore;

  /// Optional — only present when the backend includes it in the detail
  /// payload (the documented schema does not). Empty string when absent.
  final String novelStatus;

  /// Optional rating — null when the backend does not return one.
  final double? stars;

  /// Optional source language code for translation. Empty when unknown.
  final String language;
}
