/// Central registry of all REST + SSE endpoints.
///
/// Per project rules: no hardcoded URL strings inside datasources — every
/// path lives here and is composed from [baseUrl].
class ApiEndpoints {
  const ApiEndpoints._();

  /// Base URL for the backend. Supply per environment at build time with
  /// `--dart-define=API_BASE_URL=...` (kept out of source; defaults to HTTPS).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.novel-translator.example.com',
  );

  // ---- Auth (REST) ----
  static const String login = '/auth/login';

  static const String socialLogin = '/v1/auth/login/social';

  // ---- Home / browse (REST) ----
  static const String novels = '/novels';

  // ---- Novel detail (REST) ----
  static String novelDetail(String novelId) => '/novels/$novelId';
  static String chapters(String novelId) => '/novels/$novelId/chapters';

  // ---- Reader (SSE) ----
  static String chapterStream(String novelId, String chapterId) =>
      '/novels/$novelId/chapters/$chapterId/stream';
}
