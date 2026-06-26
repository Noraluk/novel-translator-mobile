import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_detail.dart';
import 'package:novel_translator_mobile/shared/widgets/translatable_text.dart';
import 'package:novel_translator_mobile/shared/widgets/translated_summary_dialog.dart';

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
        if (detail.summary.isNotEmpty)
          _buildSummary(context: context, lang: lang),
        const SizedBox(height: 16),
        _Chips(genre: detail.genre, tags: detail.tags, lang: lang),
      ],
    );
  }

  Widget _buildSummary({required BuildContext context, required String lang}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TranslatableText(
          detail.summary,
          sourceLanguage: lang,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: AppFontSizes.body,
            height: 1.55,
            color: Color(0xFF5C6358),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () => showTranslatedSummary(
            context,
            text: detail.summary,
            sourceLanguage: lang,
          ),
          child: const Text(
            'Read more',
            style: TextStyle(
              fontSize: AppFontSizes.body,
              fontWeight: FontWeight.w700,
              color: AppColors.deepgreen,
            ),
          ),
        ),
      ],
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

  static const int _maxVisible = 6;

  @override
  Widget build(BuildContext context) {
    final visible = tags.length > _maxVisible
        ? tags.sublist(0, _maxVisible)
        : tags;
    final hidden = tags.length - visible.length;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (genre.isNotEmpty) _Chip(label: genre, primary: true),
        for (final tag in visible) _Chip(label: tag, lang: lang),
        if (hidden > 0)
          _MoreChip(count: hidden, onTap: () => _showAllTags(context)),
      ],
    );
  }

  void _showAllTags(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Tags',
                style: TextStyle(
                  fontSize: AppFontSizes.displaySection,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (genre.isNotEmpty) _Chip(label: genre, primary: true),
                      for (final tag in tags) _Chip(label: tag, lang: lang),
                    ],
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

class _MoreChip extends StatelessWidget {
  const _MoreChip({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '+$count',
          style: const TextStyle(
            fontSize: AppFontSizes.subText,
            fontWeight: FontWeight.w700,
            color: AppColors.muted,
          ),
        ),
      ),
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
