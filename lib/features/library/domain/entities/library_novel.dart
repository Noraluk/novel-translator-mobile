class LibraryNovel {
  const LibraryNovel({
    required this.novelId,
    required this.title,
    required this.authorName,
    required this.novelSource,
    required this.genre,
    required this.novelCoverUrl,
    required this.language,
    required this.characterCount,
    required this.currentEpisodeIndex,
    required this.currentEpisodeName,
    required this.episodeCount,
    required this.novelStatus,
    required this.libraryStatus,
    required this.isFavourite,
    required this.lastReadAt,
    required this.lastContentUpdatedAt,
  });

  final String novelId;
  final String title;
  final String authorName;
  final String novelSource;
  final String genre;
  final String novelCoverUrl;
  final String language;
  final int characterCount;

  /// 0-based index of the episode the reader last opened (matches the
  /// episode indexing used across the app; display with [currentChapter]).
  final int currentEpisodeIndex;
  final String currentEpisodeName;
  final int episodeCount;
  final String novelStatus;
  final String libraryStatus;
  final bool isFavourite;
  final String lastReadAt;
  final String lastContentUpdatedAt;

  /// 1-based chapter number for display (e.g. "Ch. 1").
  int get currentChapter => currentEpisodeIndex + 1;

  /// Reading progress in the range 0..1. The current episode counts as
  /// reached, so finishing the last (or only) episode reads as 100%.
  double get progress => episodeCount <= 0
      ? 0
      : (currentChapter / episodeCount).clamp(0.0, 1.0);

  LibraryNovel copyWith({bool? isFavourite}) => LibraryNovel(
    novelId: novelId,
    title: title,
    authorName: authorName,
    novelSource: novelSource,
    genre: genre,
    novelCoverUrl: novelCoverUrl,
    language: language,
    characterCount: characterCount,
    currentEpisodeIndex: currentEpisodeIndex,
    currentEpisodeName: currentEpisodeName,
    episodeCount: episodeCount,
    novelStatus: novelStatus,
    libraryStatus: libraryStatus,
    isFavourite: isFavourite ?? this.isFavourite,
    lastReadAt: lastReadAt,
    lastContentUpdatedAt: lastContentUpdatedAt,
  );
}
