class Novel {
  const Novel({
    required this.novelId,
    required this.novelTitle,
    required this.novelAuthor,
    required this.novelSource,
    required this.genre,
    required this.novelStatus,
    required this.characterCount,
    required this.novelCoverUrl,
    required this.tags,
    required this.language,
    required this.summary,
    required this.knownChapterCount,
    required this.lastUpdatedAt,
  });

  final String novelId;
  final String novelTitle;
  final String novelAuthor;
  final String novelSource;
  final String genre;
  final String novelStatus;
  final int characterCount;
  final String novelCoverUrl;
  final List<String> tags;
  final String language;
  final String summary;
  final int knownChapterCount;
  final String lastUpdatedAt;
}
