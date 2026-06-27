import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/episode.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_detail.dart';
import 'package:novel_translator_mobile/features/novel/presentation/providers/novel_detail_providers.dart';
import 'package:novel_translator_mobile/features/novel/presentation/widgets/episode_tile.dart';
import 'package:novel_translator_mobile/features/novel/presentation/widgets/novel_detail_header.dart';
import 'package:novel_translator_mobile/features/novel/presentation/widgets/novel_detail_skeleton.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/widgets/app_screen.dart';
import 'package:novel_translator_mobile/shared/widgets/translatable_text.dart';
import 'package:novel_translator_mobile/shared/widgets/translate_on_double_tap.dart';

class NovelDetailScreen extends ConsumerStatefulWidget {
  const NovelDetailScreen({
    super.key,
    required this.novelId,
    this.language = '',
  });

  final String novelId;
  final String language;

  @override
  ConsumerState<NovelDetailScreen> createState() => _NovelDetailScreenState();
}

class _NovelDetailScreenState extends ConsumerState<NovelDetailScreen> {
  static const double _maxSheet = 0.96;

  // Collapsed extent: just enough to show the sheet handle + "Chapters" header
  // resting directly on top of the continue-reading bar. Recomputed per build
  // from the screen height so it adapts to device size / safe-area inset.
  double _minSheet = 0.3;

  final _sheetController = DraggableScrollableController();
  ScrollController? _listScroll;
  final ValueNotifier<double> _headerOpacity = ValueNotifier<double>(1);

  final List<Episode> _episodes = [];
  PageInfo? _page;
  bool _loadingEpisodes = true;
  Object? _episodesError;
  bool _newestFirst = false;

  @override
  void initState() {
    super.initState();
    _loadEpisodes(page: 1);
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _headerOpacity.dispose();
    super.dispose();
  }

  void _onSheetExtent(double extent) {
    _headerOpacity.value = ((_maxSheet - extent) / (_maxSheet - _minSheet))
        .clamp(0.0, 1.0);
  }

  Future<void> _loadEpisodes({required int page}) async {
    setState(() {
      _loadingEpisodes = true;
      _episodesError = null;
    });
    try {
      final result = await ref.read(fetchEpisodesProvider)(
        widget.novelId,
        page: page,
      );
      if (!mounted) return;
      setState(() {
        _episodes
          ..clear()
          ..addAll(result.items);
        _page = result.page;
        _loadingEpisodes = false;
      });
      if (_listScroll?.hasClients ?? false) _listScroll!.jumpTo(0);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _episodesError = e;
        _loadingEpisodes = false;
      });
    }
  }

  void _goToPage(int page) {
    final totalPages = _page?.totalPages ?? 1;
    final target = page.clamp(1, totalPages < 1 ? 1 : totalPages);
    if (_loadingEpisodes || target == (_page?.page ?? 1)) return;
    _loadEpisodes(page: target);
  }

  Episode? _continueEpisode(NovelDetail detail, int total) {
    if (_episodes.isEmpty && total <= 0) return null;

    final lastEpisodeIndex = detail.lastEpisodeIndex;
    if (lastEpisodeIndex != null) {
      final maxIndex = total > 0 ? total - 1 : lastEpisodeIndex;
      final targetIndex = lastEpisodeIndex.clamp(0, maxIndex);

      for (final episode in _episodes) {
        if (episode.index == targetIndex) return episode;
      }

      return Episode(
        index: targetIndex,
        name: detail.lastEpisodeName.isNotEmpty
            ? detail.lastEpisodeName
            : 'Episode ${targetIndex + 1}',
        isRead: true,
      );
    }

    if (detail.readEpisodeCount <= 0) {
      return _episodes.isNotEmpty
          ? _episodes.first
          : const Episode(index: 0, name: 'Episode 1', isRead: false);
    }

    final maxIndex = total > 0 ? total - 1 : detail.readEpisodeCount - 1;
    final lastReadIndex = (detail.readEpisodeCount - 1).clamp(0, maxIndex);

    for (final episode in _episodes) {
      if (episode.index == lastReadIndex) return episode;
    }

    return Episode(
      index: lastReadIndex,
      name: 'Episode ${lastReadIndex + 1}',
      isRead: true,
    );
  }

  // Read state is owned by the backend (the reader screen reports progress via
  // PUT /reading-progress). On return, refetch so tiles / continue reflect it.
  Future<void> _openReader(
    Episode episode,
    int total, {
    int? initialParagraphIndex,
    double? initialScrollRatio,
  }) async {
    await context.pushNamed(
      AppRoutes.readerName,
      pathParameters: {'id': widget.novelId, 'episode': '${episode.index}'},
      extra: ReaderArgs(
        totalChapters: total,
        language: widget.language,
        initialParagraphIndex: initialParagraphIndex,
        initialScrollRatio: initialScrollRatio,
      ),
    );
    if (!mounted) return;
    ref.invalidate(novelDetailProvider(widget.novelId));
    _loadEpisodes(page: _page?.page ?? 1);
  }

  void _toggleSheet() {
    if (!_sheetController.isAttached) return;
    final mid = (_minSheet + _maxSheet) / 2;
    _animateSheetTo(_sheetController.size <= mid ? _maxSheet : _minSheet);
  }

  void _animateSheetTo(double size) {
    if (!_sheetController.isAttached) return;
    _sheetController.animateTo(
      size,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  double _handleDownY = 0;
  bool _handleDragged = false;

  void _onHandlePointerDown(PointerDownEvent e) {
    _handleDownY = e.position.dy;
    _handleDragged = false;
  }

  void _onHandlePointerMove(PointerMoveEvent e) {
    if (!_sheetController.isAttached) return;
    if ((e.position.dy - _handleDownY).abs() > 6) _handleDragged = true;
    if (!_handleDragged) return;
    final height = MediaQuery.of(context).size.height;
    final next = (_sheetController.size - e.delta.dy / height).clamp(
      _minSheet,
      _maxSheet,
    );
    _sheetController.jumpTo(next);
  }

  void _onHandlePointerUp(PointerUpEvent e) {
    if (!_sheetController.isAttached) return;
    if (!_handleDragged) {
      _toggleSheet();
      return;
    }
    // Snap by drag direction, not by mid-point, so dragging down even a little
    // collapses the sheet fully (instead of springing back up).
    final draggedDown = e.position.dy > _handleDownY;
    _animateSheetTo(draggedDown ? _minSheet : _maxSheet);
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(novelDetailProvider(widget.novelId));

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: AppScreen(
        padding: EdgeInsetsGeometry.only(top: 5),
        child: SafeArea(
          bottom: false,
          child: detailAsync.when(
            loading: () => const NovelDetailSkeleton(),
            error: (error, _) => _ErrorView(
              message: '$error',
              onRetry: () =>
                  ref.invalidate(novelDetailProvider(widget.novelId)),
            ),
            data: (detail) => _buildContent(detail),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(NovelDetail detail) {
    final total = detail.episodeCount > 0
        ? detail.episodeCount
        : (_page?.total ?? _episodes.length);
    final readCount = detail.readEpisodeCount;
    final continueEpisode = _continueEpisode(detail, total);

    // Collapsed sheet rests right above the continue-reading bar, showing only
    // the handle + "All chapters" hint. The chapters header / sorting /
    // pagination scroll into view as the sheet is dragged up.
    final collapsedPx = 118 + MediaQuery.of(context).padding.bottom;

    return TranslateOnDoubleTap(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackH = constraints.maxHeight;
          _minSheet = stackH > 0
              ? (collapsedPx / stackH).clamp(0.12, _maxSheet - 0.1)
              : 0.3;

          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: collapsedPx,
                child: ValueListenableBuilder<double>(
                  valueListenable: _headerOpacity,
                  child: RepaintBoundary(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TopBar(onBack: _pop),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                            child: NovelDetailHeader(detail: detail),
                          ),
                        ),
                      ],
                    ),
                  ),
                  builder: (context, opacity, child) => IgnorePointer(
                    ignoring: opacity < 0.05,
                    child: Opacity(opacity: opacity, child: child),
                  ),
                ),
              ),
              NotificationListener<DraggableScrollableNotification>(
                onNotification: (n) {
                  _onSheetExtent(n.extent);
                  return false;
                },
                child: DraggableScrollableSheet(
                  controller: _sheetController,
                  initialChildSize: _minSheet,
                  minChildSize: _minSheet,
                  maxChildSize: _maxSheet,
                  snap: true,
                  builder: (context, scrollController) =>
                      _buildSheet(readCount, total, scrollController),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _ContinueBar(
                  episode: continueEpisode,
                  readCount: readCount,
                  total: total,
                  language: widget.language,
                  onRead: () {
                    if (continueEpisode != null) {
                      _openReader(
                        continueEpisode,
                        total,
                        initialParagraphIndex: detail.paragraphIndex,
                        initialScrollRatio: detail.scrollRatio,
                      );
                    }
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSheet(
    int readCount,
    int total,
    ScrollController scrollController,
  ) {
    _listScroll = scrollController;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Only the drag handle + hint is pinned; everything else scrolls so
          // the sheet can collapse all the way down to just this peek.
          Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _onHandlePointerDown,
            onPointerMove: _onHandlePointerMove,
            onPointerUp: _onHandlePointerUp,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0x22000000),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<double>(
                  valueListenable: _headerOpacity,
                  builder: (context, opacity, _) => Opacity(
                    opacity: opacity,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.format_list_bulleted_rounded,
                          size: 16,
                          color: AppColors.deepgreen,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'All chapters',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepgreen,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          opacity > 0.5
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: AppColors.deepgreen,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          Expanded(
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: _ChaptersHeader(
                      readCount: readCount,
                      total: total,
                      newestFirst: _newestFirst,
                      onToggleOrder: () =>
                          setState(() => _newestFirst = !_newestFirst),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _PaginationBar(
                    page: _page,
                    loading: _loadingEpisodes,
                    onPrev: () => _goToPage((_page?.page ?? 1) - 1),
                    onNext: () => _goToPage((_page?.page ?? 1) + 1),
                    onSelect: _goToPage,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0x14000000),
                  ),
                ),
                _buildEpisodesSliver(),
                const SliverToBoxAdapter(child: SizedBox(height: 110)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEpisodesSliver() {
    if (_loadingEpisodes) {
      return const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        sliver: SliverToBoxAdapter(child: EpisodeListSkeleton()),
      );
    }

    if (_episodesError != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: _ErrorView(
            message: '$_episodesError',
            onRetry: () => _loadEpisodes(page: 1),
          ),
        ),
      );
    }

    if (_episodes.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: Text(
              'No episodes yet',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
        ),
      );
    }

    final total = _page?.total ?? _episodes.length;
    final indexed = [for (final e in _episodes) (e.index + 1, e)];
    final view = _newestFirst ? indexed.reversed.toList() : indexed;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: view.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, thickness: 1, color: Color(0x14000000)),
        itemBuilder: (context, index) {
          final (ordinal, episode) = view[index];
          return EpisodeTile(
            episode: episode,
            ordinal: ordinal,
            language: widget.language,
            onTap: () => _openReader(episode, total),
          );
        },
      ),
    );
  }

  void _pop() {
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CircleButton(icon: Icons.arrow_back_ios_new_rounded, onTap: onBack),
          Row(
            children: [
              _CircleButton(icon: Icons.bookmark_border_rounded, onTap: () {}),
              const SizedBox(width: 8),
              _CircleButton(icon: Icons.more_horiz_rounded, onTap: () {}),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.7),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: Colors.black87),
        ),
      ),
    );
  }
}

class _ChaptersHeader extends StatelessWidget {
  const _ChaptersHeader({
    required this.readCount,
    required this.total,
    required this.newestFirst,
    required this.onToggleOrder,
  });

  final int readCount;
  final int total;
  final bool newestFirst;
  final VoidCallback onToggleOrder;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chapters',
                style: TextStyle(
                  fontSize: AppFontSizes.displayHome,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$readCount read · $total total',
                style: const TextStyle(
                  fontSize: AppFontSizes.caption,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: onToggleOrder,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.black87,
            side: const BorderSide(color: Color(0x33000000)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            visualDensity: VisualDensity.compact,
          ),
          icon: const Icon(Icons.swap_vert_rounded, size: 16),
          label: Text(
            newestFirst ? 'Newest' : 'Oldest',
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.page,
    required this.loading,
    required this.onPrev,
    required this.onNext,
    required this.onSelect,
  });

  final PageInfo? page;
  final bool loading;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final current = page?.page ?? 1;
    final totalPages = (page?.totalPages ?? 1).clamp(1, 1 << 30);
    final limit = page?.limit ?? 0;
    final total = page?.total ?? 0;
    final hasPrev = page?.hasPrev ?? false;
    final hasNext = page?.hasNext ?? false;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          _ArrowButton(
            icon: Icons.chevron_left_rounded,
            enabled: hasPrev && !loading,
            onTap: onPrev,
          ),
          Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Ch. ',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption,
                      color: AppColors.muted,
                    ),
                  ),
                  _PageDropdown(
                    current: current,
                    totalPages: totalPages,
                    limit: limit,
                    total: total,
                    onSelect: onSelect,
                  ),
                ],
              ),
            ),
          ),
          _ArrowButton(
            icon: Icons.chevron_right_rounded,
            enabled: hasNext && !loading,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AppColors.sage.withValues(alpha: 0.14) : Colors.black12,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            size: 22,
            color: enabled ? AppColors.deepgreen : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

class _PageDropdown extends StatelessWidget {
  const _PageDropdown({
    required this.current,
    required this.totalPages,
    required this.limit,
    required this.total,
    required this.onSelect,
  });

  final int current;
  final int totalPages;
  final int limit;
  final int total;
  final ValueChanged<int> onSelect;

  String _rangeLabel(int p) {
    if (limit <= 0) return '$p';
    final start = (p - 1) * limit + 1;
    final end = total > 0 ? (p * limit).clamp(1, total) : p * limit;
    return start == end ? '$start' : '$start–$end';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.sage.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: current.clamp(1, totalPages),
          isDense: true,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: AppColors.deepgreen,
          ),
          style: const TextStyle(
            fontSize: AppFontSizes.displaySubheading,
            fontWeight: FontWeight.w700,
            color: AppColors.deepgreen,
          ),
          items: [
            for (var p = 1; p <= totalPages; p++)
              DropdownMenuItem(value: p, child: Text(_rangeLabel(p))),
          ],
          onChanged: (v) {
            if (v != null) onSelect(v);
          },
        ),
      ),
    );
  }
}

class _ContinueBar extends StatelessWidget {
  const _ContinueBar({
    required this.episode,
    required this.readCount,
    required this.total,
    required this.language,
    required this.onRead,
  });

  final Episode? episode;
  final int readCount;
  final int total;
  final String language;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? (readCount / total).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        14 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'CONTINUE · ${(progress * 100).round()}%',
                  style: const TextStyle(
                    fontSize: AppFontSizes.eyebrow,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                episode == null
                    ? const Text(
                        'Start reading',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.displaySubheading,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      )
                    : TranslatableText(
                        episode!.name,
                        sourceLanguage: language,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppFontSizes.displaySubheading,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: const Color(0x1A6FB089),
                    color: AppColors.sage,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: onRead,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sage,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: const Text(
              'Read',
              style: TextStyle(
                fontSize: AppFontSizes.displaySubheading,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
