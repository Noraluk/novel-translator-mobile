import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_detail.dart';
import 'package:novel_translator_mobile/shared/widgets/translatable_text.dart';

class NovelDetailHeader extends StatelessWidget {
  const NovelDetailHeader({super.key, required this.detail});

  final NovelDetail detail;

  @override
  Widget build(BuildContext context) {
    final lang = detail.language;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Cover(url: detail.novelCoverUrl, seed: detail.novelId),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (detail.novelStatus.isNotEmpty) ...[
                    _StatusPill(status: detail.novelStatus),
                    const SizedBox(height: 10),
                  ],
                  TranslatableText(
                    detail.novelTitle,
                    sourceLanguage: lang,
                    style: const TextStyle(
                      fontSize: AppFontSizes.displayHome,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    detail.novelAuthor,
                    style: const TextStyle(
                      fontSize: AppFontSizes.caption,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _RatingRow(stars: detail.stars, source: detail.novelSource),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (detail.genre.isNotEmpty || detail.tags.isNotEmpty) ...[
          _Chips(genre: detail.genre, tags: detail.tags, lang: lang),
          const SizedBox(height: 14),
        ],
        if (detail.summary.isNotEmpty)
          Expanded(
            child: _SummaryBox(summary: detail.summary, lang: lang),
          ),
      ],
    );
  }
}

class _SummaryBox extends StatefulWidget {
  const _SummaryBox({required this.summary, required this.lang});

  final String summary;
  final String lang;

  @override
  State<_SummaryBox> createState() => _SummaryBoxState();
}

class _SummaryBoxState extends State<_SummaryBox> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      child: SingleChildScrollView(
        controller: _controller,
        primary: false,
        padding: const EdgeInsets.only(right: 8),
        child: TranslatableText(
          widget.summary,
          sourceLanguage: widget.lang,
          style: const TextStyle(
            fontSize: AppFontSizes.body,
            height: 1.55,
            color: Color(0xFF5C6358),
          ),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url, required this.seed});

  final String url;
  final String seed;

  static const List<Color> _palette = [
    AppColors.sage,
    Color(0xFFB9DCF0),
    Color(0xFFE6B84B),
    Color(0xFF8B7BC7),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _palette[seed.hashCode.abs() % _palette.length];
    final fallback = Container(
      color: color,
      alignment: Alignment.center,
      child: Icon(
        Icons.brightness_1_outlined,
        size: 48,
        color: Colors.white.withValues(alpha: 0.22),
      ),
    );

    return Container(
      width: 116,
      height: 158,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : fallback,
              errorBuilder: (context, _, _) => fallback,
            ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final ongoing = status.toLowerCase() == 'ongoing';
    final color = ongoing ? AppColors.sage : const Color(0xFF8B7BC7);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            ongoing ? 'Ongoing' : status,
            style: TextStyle(
              fontSize: AppFontSizes.subText,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.stars, required this.source});

  final double? stars;
  final String source;

  String get _sourceLabel =>
      source.isEmpty ? '' : source[0].toUpperCase() + source.substring(1);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (stars != null) ...[
          const Icon(Icons.star_rounded, size: 16, color: Color(0xFFE6B84B)),
          const SizedBox(width: 4),
          Text(
            stars!.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          if (_sourceLabel.isNotEmpty)
            const Text(
              '  ·  ',
              style: TextStyle(
                fontSize: AppFontSizes.caption,
                color: AppColors.muted,
              ),
            ),
        ],
        if (_sourceLabel.isNotEmpty)
          Text(
            _sourceLabel,
            style: const TextStyle(
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.genre, required this.tags, required this.lang});

  final String genre;
  final List<String> tags;
  final String lang;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (genre.isNotEmpty) _Chip(label: genre, primary: true),
        for (final tag in tags) _Chip(label: tag, lang: lang),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.primary = false, this.lang});

  final String label;
  final bool primary;
  final String? lang;

  @override
  Widget build(BuildContext context) {
    final color = primary ? const Color(0xFFE07B2E) : AppColors.deepgreen;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TranslatableText(
        label,
        sourceLanguage: primary ? null : lang,
        style: TextStyle(
          fontSize: AppFontSizes.subText,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
