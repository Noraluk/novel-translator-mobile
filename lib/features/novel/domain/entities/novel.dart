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

  /// Source language code of the novel (e.g. 'ja', 'ko', 'zh') as returned by
  /// the API. Drives which on-device model is used when translating to Thai.
  final String language;

  /// Short synopsis shown under the genre/tags row.
  final String summary;
}
