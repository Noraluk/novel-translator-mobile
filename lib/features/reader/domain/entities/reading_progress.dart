class ReadingProgress {
  const ReadingProgress({
    required this.episodeIndex,
    required this.episodeName,
    required this.paragraphIndex,
    required this.scrollRatio,
  });

  final int episodeIndex;
  final String episodeName;
  final int? paragraphIndex;
  final double? scrollRatio;
}
