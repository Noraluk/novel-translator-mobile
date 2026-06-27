import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/chapter_summary.dart';
import 'package:novel_translator_mobile/features/reader/presentation/providers/reader_providers.dart';
import 'package:novel_translator_mobile/features/reader/presentation/providers/reader_settings_provider.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_palette.dart';
import 'package:novel_translator_mobile/shared/widgets/translatable_text.dart';

class ReaderTocSheet extends ConsumerStatefulWidget {
  const ReaderTocSheet({
    super.key,
    required this.novelId,
    required this.currentIndex,
    required this.totalChapters,
    required this.language,
    required this.onSelect,
  });

  final String novelId;
  final int currentIndex;
  final int totalChapters;
  final String language;
  final ValueChanged<int> onSelect;

  static Future<void> show(
    BuildContext context, {
    required String novelId,
    required int currentIndex,
    required int totalChapters,
    required String language,
    required ValueChanged<int> onSelect,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReaderTocSheet(
        novelId: novelId,
        currentIndex: currentIndex,
        totalChapters: totalChapters,
        language: language,
        onSelect: onSelect,
      ),
    );
  }

  @override
  ConsumerState<ReaderTocSheet> createState() => _ReaderTocSheetState();
}

class _ReaderTocSheetState extends ConsumerState<ReaderTocSheet> {
  static const int _limit = 40;

  final _scroll = ScrollController();
  final _centerKey = const ValueKey('toc-center');

  final List<ChapterSummary> _items = [];
  int _lowPage = 1;
  int _highPage = 1;
  bool _hasUp = false;
  bool _hasDown = false;
  bool _loadingUp = false;
  bool _loadingDown = false;
  bool _initialLoading = true;
  int _total = 0;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _total = widget.totalChapters;
    _scroll.addListener(_onScroll);
    _loadInitial();
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    final page = (widget.currentIndex ~/ _limit) + 1;
    try {
      final result = await ref.read(fetchChaptersProvider)(
        widget.novelId,
        page: page,
        limit: _limit,
      );
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.items);
        _lowPage = result.page.page;
        _highPage = result.page.page;
        _hasUp = result.page.hasPrev;
        _hasDown = result.page.hasNext;
        _total = result.page.total > 0 ? result.page.total : _total;
        _initialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _initialLoading = false;
      });
    }
  }

  void _onScroll() {
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 600) _loadDown();
    if (pos.pixels <= pos.minScrollExtent + 600) _loadUp();
  }

  Future<void> _loadDown() async {
    if (_loadingDown || !_hasDown) return;
    setState(() => _loadingDown = true);
    try {
      final result = await ref.read(fetchChaptersProvider)(
        widget.novelId,
        page: _highPage + 1,
        limit: _limit,
      );
      if (!mounted) return;
      setState(() {
        _highPage += 1;
        _hasDown = result.page.hasNext;
        _mergeAppend(result.items);
        _loadingDown = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingDown = false);
    }
  }

  Future<void> _loadUp() async {
    if (_loadingUp || !_hasUp || _lowPage <= 1) return;
    setState(() => _loadingUp = true);
    try {
      final result = await ref.read(fetchChaptersProvider)(
        widget.novelId,
        page: _lowPage - 1,
        limit: _limit,
      );
      if (!mounted) return;
      setState(() {
        _lowPage -= 1;
        _hasUp = result.page.hasPrev;
        _mergeAppend(result.items);
        _loadingUp = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingUp = false);
    }
  }

  void _mergeAppend(List<ChapterSummary> incoming) {
    final seen = {for (final e in _items) e.index};
    for (final e in incoming) {
      if (seen.add(e.index)) _items.add(e);
    }
    _items.sort((a, b) => a.index.compareTo(b.index));
  }

  void _select(int index) {
    Navigator.of(context).pop();
    widget.onSelect(index);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(readerSettingsProvider);
    final palette = ReaderPalette.of(settings.mode);

    return FractionallySizedBox(
      heightFactor: 0.86,
      child: Container(
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            _Handle(palette: palette),
            _Header(palette: palette, total: _total),
            Divider(height: 1, thickness: 1, color: palette.divider),
            Expanded(child: _buildList(palette)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(ReaderPalette palette) {
    if (_initialLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: palette.accent,
          strokeWidth: 2.5,
        ),
      );
    }

    if (_error != null && _items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 36, color: palette.muted),
              const SizedBox(height: 12),
              Text(
                '$_error',
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.muted),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  setState(() {
                    _error = null;
                    _initialLoading = true;
                  });
                  _loadInitial();
                },
                style: TextButton.styleFrom(foregroundColor: palette.accent),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final before = [
      for (final e in _items)
        if (e.index < widget.currentIndex) e,
    ].reversed.toList();
    final after = [
      for (final e in _items)
        if (e.index >= widget.currentIndex) e,
    ];

    return CustomScrollView(
      controller: _scroll,
      center: _centerKey,
      slivers: [
        SliverToBoxAdapter(
          child: _hasUp
              ? _LoadingRow(palette: palette, visible: _loadingUp)
              : const SizedBox.shrink(),
        ),
        SliverList.builder(
          itemCount: before.length,
          itemBuilder: (context, i) => _row(palette, before[i]),
        ),
        SliverList.builder(
          key: _centerKey,
          itemCount: after.length,
          itemBuilder: (context, i) => _row(palette, after[i]),
        ),
        SliverToBoxAdapter(
          child: _hasDown
              ? _LoadingRow(palette: palette, visible: _loadingDown)
              : const SizedBox(height: 24),
        ),
      ],
    );
  }

  Widget _row(ReaderPalette palette, ChapterSummary chapter) {
    final current = chapter.index == widget.currentIndex;
    final titleColor = current
        ? palette.accent
        : (chapter.isRead ? palette.muted : palette.bodyText);

    return Material(
      color: current
          ? palette.accent.withValues(alpha: 0.12)
          : Colors.transparent,
      child: InkWell(
        onTap: () => _select(chapter.index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  '${chapter.index + 1}',
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w700,
                    color: current ? palette.accent : palette.muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TranslatableText(
                  chapter.name,
                  sourceLanguage: widget.language,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.displaySubheading,
                    fontWeight: current ? FontWeight.w700 : FontWeight.w600,
                    color: titleColor,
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

class _Handle extends StatelessWidget {
  const _Handle({required this.palette});

  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: palette.muted.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.palette, required this.total});

  final ReaderPalette palette;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              'episodes',
              style: TextStyle(
                fontSize: AppFontSizes.displayHome,
                fontWeight: FontWeight.w800,
                color: palette.titleText,
              ),
            ),
          ),
          if (total > 0)
            Text(
              '$total ep',
              style: TextStyle(
                fontSize: AppFontSizes.body,
                fontWeight: FontWeight.w600,
                color: palette.muted,
              ),
            ),
        ],
      ),
    );
  }
}

class _LoadingRow extends StatelessWidget {
  const _LoadingRow({required this.palette, required this.visible});

  final ReaderPalette palette;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Center(
        child: visible
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: palette.accent,
                  strokeWidth: 2,
                ),
              )
            : null,
      ),
    );
  }
}
