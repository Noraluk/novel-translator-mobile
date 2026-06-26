class ApiEndpoints {
  const ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.novel-translator.example.com',
  );

  //-- auth --//
  static const String socialLogin = '/v1/auth/login/social';

  //-- novel --//
  static const String novels = '/v1/novels';

  static String novelDetail(String novelId) => '$novels/$novelId';
  static String novelEpisodes(String novelId) => '$novels/$novelId/episodes';

  //-- master data --//
  static const String genres = '/v1/genres';
  static const String novelSources = '/v1/novel-sources';
  static const String novelStatuses = '/v1/novel-statuses';
}
