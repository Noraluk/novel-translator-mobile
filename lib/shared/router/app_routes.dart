class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String homeName = 'home';

  static const String library = '/library';
  static const String libraryName = 'library';

  static const String browse = '/browse';
  static const String browseName = 'browse';

  static const String novelDetail = '/novels/:id';
  static const String novelDetailName = 'novelDetail';
  static String novelDetailPath(String id) => '/novels/$id';

  static const String profile = '/profile';
  static const String profileName = 'profile';

  static const String onboarding = '/onboarding';
  static const String onboardingName = 'onboarding';
}
