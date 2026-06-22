class ApiEndpoints {
  const ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.novel-translator.example.com',
  );

  static const String socialLogin = '/v1/auth/login/social';

  static const String novels = '/v1/novels';
}
