class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String homeName = 'home';
  static const String authLoading = '/auth-loading';
  static const String authLoadingName = 'authLoading';
  static const String newChapters = '/new-chapters';
  static const String newChaptersName = 'newChapters';

  static const String recentlyAdded = '/recently-added';
  static const String recentlyAddedName = 'recentlyAdded';

  static const String library = '/library';
  static const String libraryName = 'library';

  static const String browse = '/browse';
  static const String browseName = 'browse';

  static const String novelDetail = '/novels/:id';
  static const String novelDetailName = 'novelDetail';
  static String novelDetailPath(String id) => '/novels/$id';

  static const String reader = '/novels/:id/read/:episode';
  static const String readerName = 'reader';
  static String readerPath(String id, int episodeIndex) =>
      '/novels/$id/read/$episodeIndex';

  static const String profile = '/profile';
  static const String profileName = 'profile';

  static const String onboarding = '/onboarding';
  static const String onboardingName = 'onboarding';
}

class ReaderArgs {
  const ReaderArgs({
    this.totalChapters = 0,
    this.language = '',
    this.initialParagraphIndex,
    this.initialScrollRatio,
    this.initialIsFavourite = false,
  });

  final int totalChapters;
  final String language;
  final int? initialParagraphIndex;
  final double? initialScrollRatio;
  final bool initialIsFavourite;
}

class NovelDetailArgs {
  const NovelDetailArgs({this.language = ''});

  final String language;
}
