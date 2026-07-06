class ApiEndpoints {
  const ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.novel-translator.example.com',
  );

  //-- auth --//
  static const String socialLogin = '/v1/auth/login/social';
  static const String refresh = '/v1/auth/refresh';
  static const String logout = '/v1/auth/logout';
  static const String me = '/v1/auth/me';

  //-- novel --//
  static const String novels = '/v1/novels';
  static const String createNovel = '$novels/crawl/detail';
  static const String followingNovels = '$novels/following';
  static const String continueReading = '$novels/continue-reading';
  static const String followingNewChapters = '$followingNovels/new-chapters';
  static const String crawledToday = '$novels/crawled/today';

  static String novelDetail(String novelId) => '$novels/$novelId';
  static String novelEpisodes(String novelId) => '$novels/$novelId/episodes';
  static String novelEpisode(String novelId, int episodeIndex) =>
      '${novelEpisodes(novelId)}/$episodeIndex';
  static String novelEpisodeTranslate(String novelId, int episodeIndex) =>
      '${novelEpisode(novelId, episodeIndex)}/translate';
  static String toggleNovelFavorite(String novelId) =>
      '$novels/$novelId/favorite/toggle';
  static String readingProgress(String novelId) =>
      '$novels/$novelId/reading-progress';

  //-- usage --//
  static const String geminiUsage = '/v1/usage/gemini';

  //-- master data --//
  static const String genres = '/v1/genres';
  static const String novelSources = '/v1/novel-sources';
  static const String novelStatuses = '/v1/novel-statuses';
}
