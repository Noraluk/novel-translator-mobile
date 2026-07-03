import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/core/permissions/app_capability.dart';
import 'package:novel_translator_mobile/core/permissions/permission_providers.dart';
import 'package:novel_translator_mobile/features/auth/presentation/providers/auth_controller.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_controller.dart';
import 'package:novel_translator_mobile/features/novel/presentation/providers/novel_detail_providers.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/reader_chapter.dart';
import 'package:novel_translator_mobile/features/reader/domain/usecases/update_reading_progress.dart';
import 'package:novel_translator_mobile/features/reader/presentation/providers/reader_providers.dart';
import 'package:novel_translator_mobile/features/reader/presentation/providers/reader_settings_provider.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_bottom_bar.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_palette.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_settings_sheet.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_toc_sheet.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_top_bar.dart';
import 'package:novel_translator_mobile/shared/app_messenger.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/services/app_clipboard.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({
    super.key,
    required this.novelId,
    this.episodeIndex = 0,
    this.totalChapters = 0,
    this.language = '',
    this.initialParagraphIndex,
    this.initialScrollRatio,
    this.initialIsFavourite = false,
  });

  final String novelId;
  final int episodeIndex;
  final int totalChapters;
  final String language;
  final int? initialParagraphIndex;
  final double? initialScrollRatio;
  final bool initialIsFavourite;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen>
    with WidgetsBindingObserver {
  final _scroll = ScrollController();
  late int _episodeIndex;
  late final UpdateReadingProgress _updateReadingProgress;
  late final Future<void> _authReady;
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  final List<GlobalKey> _paragraphKeys = [];
  Timer? _progressSaveDebounce;
  Timer? _tapResetTimer;
  bool _chromeVisible = true;
  late bool _isFavourite;
  bool _savingFavourite = false;
  bool _restoredInitialPosition = false;
  bool _restoreScheduled = false;
  bool _isRestoringPosition = false;
  int? _progressSyncedForEpisode;
  bool _isLeaving = false;
  bool _copyingChapter = false;
  CopyFeedback _copyFeedback = CopyFeedback.none;
  Timer? _copyFeedbackTimer;
  bool _translatingChapter = false;
  bool _allowPop = false;
  bool _canSaveReadingProgress = false;
  int _tapCount = 0;
  String? _clipboardBuffer;
  int? _translatedEpisodeIndex;
  ReaderChapter? _translatedChapter;
  int? _lastKnownParagraphIndex;
  double? _lastKnownScrollRatio;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _episodeIndex = widget.episodeIndex;
    _isFavourite = widget.initialIsFavourite;
    _updateReadingProgress = ref.read(updateReadingProgressProvider);
    _authReady = ref
        .read(authControllerProvider.future)
        .then<void>((_) {})
        .catchError((Object _) {});
    _canSaveReadingProgress = ref
        .read(permissionPolicyProvider)
        .can(AppCapability.saveReadingProgress);
    _scroll.addListener(_onScroll);
    unawaited(
      _saveReadingProgress(
        immediate: true,
        paragraphIndex: widget.initialParagraphIndex ?? 0,
        scrollRatio: widget.initialScrollRatio ?? 0,
        includeCurrentPosition: false,
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_flushReadingProgress());
    }
  }

  @override
  void dispose() {
    unawaited(_flushReadingProgress());
    WidgetsBinding.instance.removeObserver(this);
    _progressSaveDebounce?.cancel();
    _tapResetTimer?.cancel();
    _copyFeedbackTimer?.cancel();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.position.hasContentDimensions) return;
    final max = _scroll.position.maxScrollExtent;
    // A chapter short enough to need no scrolling is fully visible → 100% read.
    final value = max <= 0 ? 1.0 : (_scroll.offset / max).clamp(0.0, 1.0);
    if ((value - _progress.value).abs() > 0.002) {
      _progress.value = value;
    }
    _lastKnownScrollRatio = value;
    _lastKnownParagraphIndex = _currentParagraphIndex();
    if (!_isRestoringPosition) _scheduleReadingProgressSave();
  }

  String _label() {
    final human = _episodeIndex + 1;
    return widget.totalChapters > 0
        ? 'Chapter $human / ${widget.totalChapters}'
        : 'Chapter $human';
  }

  bool get _hasPrev => _episodeIndex > 0;
  bool get _hasNext =>
      widget.totalChapters <= 0 || _episodeIndex < widget.totalChapters - 1;

  void _handleReaderTap(ReaderChapter? chapter) {
    _tapResetTimer?.cancel();
    _tapCount += 1;

    if (_tapCount >= 4) {
      _tapCount = 0;
      unawaited(_translateChapter(chapter, isRetry: true));
      return;
    }

    _tapResetTimer = Timer(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      if (_tapCount == 1) setState(() => _chromeVisible = !_chromeVisible);
      if (_tapCount == 3) {
        unawaited(_translateChapter(chapter, isRetry: false));
      }
      _tapCount = 0;
    });
  }

  void _openNovelDetail() {
    context.push(
      AppRoutes.novelDetailPath(widget.novelId),
      extra: NovelDetailArgs(language: widget.language),
    );
  }

  Future<void> _pop() async {
    if (_isLeaving) return;
    _isLeaving = true;
    await _flushReadingProgress();
    if (!mounted) return;
    setState(() => _allowPop = true);
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
  }

  Future<void> _goToEpisode(int index) async {
    if (index < 0) return;
    if (widget.totalChapters > 0 && index > widget.totalChapters - 1) return;
    await _flushReadingProgress();
    if (!mounted) return;
    _progress.value = 0;
    _lastKnownParagraphIndex = 0;
    _lastKnownScrollRatio = 0;
    setState(() {
      _episodeIndex = index;
      _chromeVisible = true;
      _translatedEpisodeIndex = null;
      _translatedChapter = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await _saveReadingProgress(
      immediate: true,
      paragraphIndex: 0,
      scrollRatio: 0,
      includeCurrentPosition: false,
    );
  }

  void _ensureParagraphKeys(int count) {
    if (_paragraphKeys.length == count) return;
    _paragraphKeys
      ..clear()
      ..addAll(List<GlobalKey>.generate(count, (_) => GlobalKey()));
  }

  int? _currentParagraphIndex() {
    if (_paragraphKeys.isEmpty) return null;

    final anchorY = MediaQuery.of(context).padding.top + 88;
    var current = 0;
    for (var i = 0; i < _paragraphKeys.length; i++) {
      final keyContext = _paragraphKeys[i].currentContext;
      if (keyContext == null) continue;
      final renderObject = keyContext.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.attached) continue;

      final top = renderObject.localToGlobal(Offset.zero).dy;
      if (top <= anchorY) {
        current = i;
      } else {
        break;
      }
    }
    return current;
  }

  double? _currentScrollRatio() {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) {
      return null;
    }
    final max = _scroll.position.maxScrollExtent;
    // No scrollable extent → the whole chapter fits on screen → fully read.
    if (max <= 0) return 1;
    return (_scroll.offset / max).clamp(0.0, 1.0);
  }

  void _scheduleReadingProgressSave() {
    _progressSaveDebounce?.cancel();
    _progressSaveDebounce = Timer(
      const Duration(seconds: 4),
      () => unawaited(_flushReadingProgress()),
    );
  }

  Future<void> _flushReadingProgress() {
    return _saveReadingProgress(
      immediate: true,
      paragraphIndex: _lastKnownParagraphIndex,
      scrollRatio: _lastKnownScrollRatio,
      includeCurrentPosition: false,
    );
  }

  Future<void> _saveReadingProgress({
    bool immediate = false,
    int? paragraphIndex,
    double? scrollRatio,
    bool includeCurrentPosition = true,
  }) async {
    if (immediate) _progressSaveDebounce?.cancel();

    await _authReady;

    if (!_canSaveReadingProgress) {
      return;
    }

    final currentRatio =
        scrollRatio ?? (includeCurrentPosition ? _currentScrollRatio() : null);
    final clampedRatio = currentRatio?.clamp(0.0, 1.0).toDouble();
    final currentParagraphIndex =
        paragraphIndex ??
        (includeCurrentPosition ? _currentParagraphIndex() : null);
    _lastKnownParagraphIndex = currentParagraphIndex;
    _lastKnownScrollRatio = clampedRatio;
    return _updateReadingProgress(
      widget.novelId,
      _episodeIndex,
      paragraphIndex: currentParagraphIndex,
      scrollRatio: clampedRatio,
    ).catchError((Object _) {});
  }

  Future<void> _toggleFavourite() async {
    if (_savingFavourite) return;
    final permissions = ref.read(permissionPolicyProvider);
    if (!permissions.can(AppCapability.toggleFavourite)) return;

    final previous = _isFavourite;
    setState(() {
      _savingFavourite = true;
      _isFavourite = !previous;
    });

    try {
      await ref.read(toggleNovelFavoriteProvider)(widget.novelId);
      ref.invalidate(novelDetailProvider(widget.novelId));
      ref.invalidate(browseControllerProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isFavourite = previous);
      showAppMessage(
        'Failed to update favorite',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFE38B98),
      );
    } finally {
      if (mounted) setState(() => _savingFavourite = false);
    }
  }

  String _chapterClipboardText(ReaderChapter chapter) {
    final header = <String>[
      _label(),
      if (chapter.name.trim().isNotEmpty) chapter.name.trim(),
    ].join('\n');
    final body = chapter.paragraphs
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .join('\n\n');

    if (body.isEmpty) return header;
    return '$header\n\n$body';
  }

  String _chapterTranslationText(ReaderChapter chapter) {
    final parts = <String>[
      if (chapter.name.trim().isNotEmpty) chapter.name.trim(),
      ...chapter.paragraphs.map((paragraph) => paragraph.trim()),
    ].where((part) => part.isNotEmpty);
    return parts.join('\n');
  }

  ReaderChapter _translatedReaderChapter(
    ReaderChapter source,
    String translatedText,
  ) {
    final lines = [
      for (final line in translatedText.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    if (lines.isEmpty) return source;

    final translatedName = lines.length > 1 ? lines.first : source.name;
    final paragraphs = lines.length > 1 ? lines.skip(1).toList() : lines;
    return ReaderChapter(
      episodeIndex: source.episodeIndex,
      name: translatedName,
      paragraphs: paragraphs,
    );
  }

  Future<void> _translateChapter(
    ReaderChapter? chapter, {
    required bool isRetry,
  }) async {
    if (_translatingChapter || chapter == null) return;

    final permissions = ref.read(permissionPolicyProvider);
    if (!permissions.can(AppCapability.useTranslation)) {
      return;
    }

    final text = _chapterTranslationText(chapter);
    if (text.trim().isEmpty) return;

    setState(() => _translatingChapter = true);
    try {
      final translated = await ref.read(translateChapterTextProvider)(
        widget.novelId,
        chapter.episodeIndex,
        text,
        isRetry: isRetry,
      );
      if (!mounted || translated.trim().isEmpty) return;
      setState(() {
        _translatedEpisodeIndex = chapter.episodeIndex;
        _translatedChapter = _translatedReaderChapter(chapter, translated);
      });
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } catch (e) {
      if (!mounted) return;
      showAppMessage(
        e is AppException ? e.message : 'try again',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFE38B98),
      );
    } finally {
      if (mounted) setState(() => _translatingChapter = false);
    }
  }

  Future<void> _copyChapter(
    ReaderChapter? chapter, {
    required bool append,
  }) async {
    if (_copyingChapter || chapter == null) return;

    setState(() => _copyingChapter = true);
    try {
      final text = _chapterClipboardText(chapter);
      final nextText = append ? _appendClipboardText(text) : text;
      await AppClipboard.setText(nextText);
      _clipboardBuffer = nextText;
      if (!mounted) return;
      // No in-app toast: on Android it would stack on top of the system
      // "copied to clipboard" alert (which can't be disabled). Instead flash a
      // transient check on the copy button so the user still knows whether a
      // plain copy or an append just happened.
      _copyFeedbackTimer?.cancel();
      setState(
        () => _copyFeedback = append
            ? CopyFeedback.appended
            : CopyFeedback.copied,
      );
      _copyFeedbackTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _copyFeedback = CopyFeedback.none);
      });
    } catch (e, st) {
      debugPrint('copy chapter failed: $e\n$st');
      if (!mounted) return;
      showAppMessage(
        'Failed to copy chapter',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFE38B98),
      );
    } finally {
      if (mounted) setState(() => _copyingChapter = false);
    }
  }

  String _appendClipboardText(String text) {
    final existing = _clipboardBuffer?.trimRight();
    if (existing == null || existing.isEmpty) return text;
    return '$existing\n\n$text';
  }

  /// Once per displayed chapter, compute reading progress after it lays out.
  /// The scroll listener only fires while scrolling, so a chapter that fits
  /// without scrolling would otherwise never leave 0% — here it reads as 100%.
  /// Restoring a saved position owns the value, so we skip while that runs.
  void _syncProgressAfterLayout(ReaderChapter chapter) {
    if (_progressSyncedForEpisode == chapter.episodeIndex) return;
    _progressSyncedForEpisode = chapter.episodeIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || _isRestoringPosition) return;
      final ratio = _currentScrollRatio();
      if (ratio == null) return;
      _progress.value = ratio;
      _lastKnownScrollRatio = ratio;
    });
  }

  void _restoreInitialPosition(ReaderChapter chapter) {
    if (_restoredInitialPosition || _restoreScheduled) return;
    if (_episodeIndex != widget.episodeIndex) return;
    if (widget.initialParagraphIndex == null &&
        widget.initialScrollRatio == null) {
      _restoredInitialPosition = true;
      return;
    }

    _restoreScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoreScheduled = false;
      if (!mounted || !_scroll.hasClients) return;

      _isRestoringPosition = true;
      final paragraphIndex = chapter.paragraphs.isEmpty
          ? null
          : widget.initialParagraphIndex;
      final targetParagraph = paragraphIndex
          ?.clamp(0, chapter.paragraphs.length - 1)
          .toInt();
      final targetRatio = widget.initialScrollRatio?.clamp(0.0, 1.0).toDouble();
      final shouldStartAtTop =
          (targetParagraph == null || targetParagraph == 0) &&
          (targetRatio == null || targetRatio <= 0.001);

      if (shouldStartAtTop) {
        _scroll.jumpTo(0);
      } else if (targetParagraph != null &&
          targetParagraph >= 0 &&
          targetParagraph < _paragraphKeys.length) {
        final targetContext = _paragraphKeys[targetParagraph].currentContext;
        if (targetContext != null) {
          Scrollable.ensureVisible(
            targetContext,
            alignment: 0.12,
            duration: Duration.zero,
          );
        }
      } else if (targetRatio != null) {
        final targetOffset = _scroll.position.maxScrollExtent * targetRatio;
        _scroll.jumpTo(targetOffset);
      }

      final ratio = _currentScrollRatio();
      if (ratio != null) _progress.value = ratio;
      _lastKnownScrollRatio = ratio;
      _lastKnownParagraphIndex = _currentParagraphIndex();
      _restoredInitialPosition = true;
      Future<void>.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _isRestoringPosition = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(readerSettingsProvider);
    final palette = ReaderPalette.of(settings.mode);
    final permissions = ref.watch(permissionPolicyProvider);
    _canSaveReadingProgress = permissions.can(
      AppCapability.saveReadingProgress,
    );
    final canViewFavourite = permissions.can(AppCapability.viewFavourite);
    final canViewGeminiUsage = permissions.can(AppCapability.viewGeminiUsage);
    final chapterAsync = ref.watch(
      episodeContentProvider((
        novelId: widget.novelId,
        episodeIndex: _episodeIndex,
      )),
    );

    final chapter = chapterAsync.asData?.value;
    final visibleChapter = _translatedEpisodeIndex == chapter?.episodeIndex
        ? _translatedChapter
        : null;
    final displayedChapter = visibleChapter ?? chapter;
    if (displayedChapter != null) {
      _ensureParagraphKeys(displayedChapter.paragraphs.length);
      _restoreInitialPosition(displayedChapter);
      _syncProgressAfterLayout(displayedChapter);
    }

    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_pop());
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: palette.overlayStyle.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: palette.background,
          body: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _handleReaderTap(chapter),
                  child: chapterAsync.when(
                    loading: () => _LoadingView(palette: palette),
                    error: (error, _) => _ErrorView(
                      palette: palette,
                      message: '$error',
                      onRetry: () => ref.invalidate(
                        episodeContentProvider((
                          novelId: widget.novelId,
                          episodeIndex: _episodeIndex,
                        )),
                      ),
                    ),
                    data: (data) => _ChapterContent(
                      scroll: _scroll,
                      chapter: _translatedEpisodeIndex == data.episodeIndex
                          ? (_translatedChapter ?? data)
                          : data,
                      palette: palette,
                      settings: settings,
                      paragraphKeys: _paragraphKeys,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _translatingChapter ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: _TranslatingOverlay(palette: palette),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _Slide(
                  visible: _chromeVisible,
                  fromTop: true,
                  child: Container(
                    color: palette.barColor,
                    child: SafeArea(
                      bottom: false,
                      child: ReaderTopBar(
                        palette: palette,
                        label: _label(),
                        title: displayedChapter?.name ?? '',
                        copyFeedback: _copyFeedback,
                        onBack: () => unawaited(_pop()),
                        onTitleTap: _openNovelDetail,
                        onCopy: () => unawaited(
                          _copyChapter(displayedChapter, append: false),
                        ),
                        onAppendCopy: () => unawaited(
                          _copyChapter(displayedChapter, append: true),
                        ),
                        onMore: () => ReaderSettingsSheet.show(
                          context,
                          showGeminiUsage: canViewGeminiUsage,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _Slide(
                  visible: _chromeVisible,
                  fromTop: false,
                  child: ValueListenableBuilder<double>(
                    valueListenable: _progress,
                    builder: (context, progress, _) => ReaderBottomBar(
                      palette: palette,
                      mode: settings.mode,
                      progress: progress,
                      showFavourite: canViewFavourite,
                      isFavourite: _isFavourite,
                      hasPrev: _hasPrev,
                      hasNext: _hasNext,
                      onPrev: () => unawaited(_goToEpisode(_episodeIndex - 1)),
                      onNext: () => unawaited(_goToEpisode(_episodeIndex + 1)),
                      onToc: () => ReaderTocSheet.show(
                        context,
                        novelId: widget.novelId,
                        currentIndex: _episodeIndex,
                        totalChapters: widget.totalChapters,
                        language: widget.language,
                        onSelect: (index) => unawaited(_goToEpisode(index)),
                      ),
                      onToggleTheme: () => ref
                          .read(readerSettingsProvider.notifier)
                          .toggleMode(),
                      onToggleFavourite: _savingFavourite
                          ? () {}
                          : () => unawaited(_toggleFavourite()),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TranslatingOverlay extends StatelessWidget {
  const _TranslatingOverlay({required this.palette});

  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.barColor.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.divider),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: palette.accent,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Translating...',
                style: TextStyle(
                  fontSize: AppFontSizes.body,
                  fontWeight: FontWeight.w700,
                  color: palette.titleText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterContent extends StatelessWidget {
  const _ChapterContent({
    required this.scroll,
    required this.chapter,
    required this.palette,
    required this.settings,
    required this.paragraphKeys,
  });

  final ScrollController scroll;
  final ReaderChapter chapter;
  final ReaderPalette palette;
  final ReaderSettings settings;
  final List<GlobalKey> paragraphKeys;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bodyStyle = TextStyle(
      fontFamily: settings.fontFamily,
      fontSize: AppFontSizes.serifReaderBody * settings.fontScale,
      height: settings.lineHeight,
      color: palette.bodyText,
    );

    // SingleChildScrollView lays out the whole chapter, so maxScrollExtent is
    // exact and stable from the start — reading progress climbs smoothly
    // instead of jittering as a lazy ListView refines its estimate.
    return SingleChildScrollView(
      key: ValueKey(chapter.episodeIndex),
      controller: scroll,
      padding: EdgeInsets.fromLTRB(24, topInset + 80, 24, bottomInset + 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < chapter.paragraphs.length; i++)
            Padding(
              key: i < paragraphKeys.length ? paragraphKeys[i] : null,
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(chapter.paragraphs[i], style: bodyStyle),
            ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '◆ ◆ ◆',
              style: TextStyle(
                fontSize: AppFontSizes.body,
                color: palette.muted,
                letterSpacing: 4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.palette});

  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(color: palette.accent, strokeWidth: 2.5),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.palette,
    required this.message,
    required this.onRetry,
  });

  final ReaderPalette palette;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 40, color: palette.muted),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.muted),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: palette.accent),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.visible,
    required this.fromTop,
    required this.child,
  });

  final bool visible;
  final bool fromTop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: visible ? Offset.zero : Offset(0, fromTop ? -1 : 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: child,
      ),
    );
  }
}
