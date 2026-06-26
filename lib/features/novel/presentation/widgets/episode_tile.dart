import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/episode.dart';
import 'package:novel_translator_mobile/shared/widgets/translatable_text.dart';

class EpisodeTile extends StatelessWidget {
  const EpisodeTile({
    super.key,
    required this.episode,
    required this.ordinal,
    this.language,
    this.onTap,
  });

  final Episode episode;
  final int ordinal;
  final String? language;
  final VoidCallback? onTap;

  static const Color _readGrey = Color(0xFFAFB4AB);

  @override
  Widget build(BuildContext context) {
    final read = episode.isRead;

    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: read ? 0.7 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  '$ordinal',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w600,
                    color: read ? _readGrey : const Color(0xFF9AA394),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TranslatableText(
                  episode.name,
                  sourceLanguage: language,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.displaySubheading,
                    fontWeight: read ? FontWeight.w500 : FontWeight.w600,
                    color: read ? _readGrey : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                read ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                size: read ? 18 : 22,
                color: read ? AppColors.sage : AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
