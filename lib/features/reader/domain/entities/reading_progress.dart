class ReadingProgress {
  const ReadingProgress({
    required this.episodeIndex,
    required this.episodeName,
    required this.paragraphIndex,
    required this.scrollRatio,
    this.readingProgressPercent,
  });

  final int episodeIndex;
  final String episodeName;
  final int? paragraphIndex;
  final double? scrollRatio;

  /// Overall reading progress as a 0..100 percentage reported by the backend.
  final double? readingProgressPercent;
}
