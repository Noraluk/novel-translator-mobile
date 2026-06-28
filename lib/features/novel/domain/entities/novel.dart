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
    required this.isFavourite,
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
  final bool isFavourite;

  Novel copyWith({bool? isFavourite}) => Novel(
    novelId: novelId,
    novelTitle: novelTitle,
    novelAuthor: novelAuthor,
    novelSource: novelSource,
    genre: genre,
    novelStatus: novelStatus,
    characterCount: characterCount,
    novelCoverUrl: novelCoverUrl,
    tags: tags,
    language: language,
    summary: summary,
    knownChapterCount: knownChapterCount,
    lastUpdatedAt: lastUpdatedAt,
    isFavourite: isFavourite ?? this.isFavourite,
  );
}
