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
    final dateLabel = _formatEpisodeDate(episode.createdAt);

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TranslatableText(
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
                    if (dateLabel != null) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: read ? _readGrey : AppColors.muted,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              dateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: read ? _readGrey : AppColors.muted,
                                fontSize: AppFontSizes.subText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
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

String? _formatEpisodeDate(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;

  final parsed = DateTime.tryParse(trimmed);
  final date = parsed?.toUtc().add(const Duration(hours: 7));
  if (date == null) return trimmed;

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final month = months[date.month - 1];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$month ${date.day}, ${date.year} · $hour:$minute';
}
