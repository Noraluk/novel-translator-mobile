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
    this.readingProgressPercent,
  });

  final String novelId;
  final String title;
  final String authorName;
  final String novelSource;
  final String genre;
  final String novelCoverUrl;
  final String language;
  final int characterCount;

  /// 0-based index of the episode the reader last opened. Null means the
  /// backend did not include reading progress for this followed novel yet.
  final int? currentEpisodeIndex;
  final String currentEpisodeName;
  final int episodeCount;
  final String novelStatus;
  final String libraryStatus;
  final bool isFavourite;
  final String lastReadAt;
  final String lastContentUpdatedAt;

  /// Reading progress as a 0..100 percentage reported by the backend. Null
  /// when the backend did not include it; falls back to the episode ratio.
  final double? readingProgressPercent;

  bool get hasReadingProgress =>
      currentEpisodeIndex != null || readingProgressPercent != null;

  /// 1-based chapter number for display (e.g. "Ch. 1"), or 0 when the novel
  /// has been followed but not opened yet.
  int get currentChapter =>
      currentEpisodeIndex == null ? 0 : currentEpisodeIndex! + 1;

  /// Reading progress in the range 0..1. Prefers the backend-supplied
  /// percentage; otherwise derives it from the current episode.
  double get progress {
    final pct = readingProgressPercent;
    if (pct != null) return (pct / 100).clamp(0.0, 1.0);
    return episodeCount <= 0
        ? 0
        : (currentChapter / episodeCount).clamp(0.0, 1.0);
  }

  /// Progress as a 0..100 percentage (e.g. 37.5); format for display.
  double get progressPercent => progress * 100;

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
    readingProgressPercent: readingProgressPercent,
  );
}
