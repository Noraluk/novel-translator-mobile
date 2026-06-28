import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_palette.dart';

class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({
    super.key,
    required this.palette,
    required this.label,
    required this.title,
    required this.onBack,
    required this.onCopy,
    required this.onAppendCopy,
    required this.onMore,
  });

  final ReaderPalette palette;
  final String label;
  final String title;
  final VoidCallback onBack;
  final VoidCallback onCopy;
  final VoidCallback onAppendCopy;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: palette.barColor,
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 8),
      child: Row(
        children: [
          _IconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            color: palette.icon,
            onTap: onBack,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.subText,
                    fontWeight: FontWeight.w600,
                    color: palette.muted,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.displaySubheading,
                    fontWeight: FontWeight.w700,
                    color: palette.titleText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: 'Copy chapter',
            child: _IconButton(
              icon: Icons.content_copy_rounded,
              color: palette.icon,
              onTap: onCopy,
              onLongPress: onAppendCopy,
            ),
          ),
          const SizedBox(width: 6),
          _IconButton(
            icon: Icons.more_horiz_rounded,
            color: palette.icon,
            onTap: onMore,
            badge: true,
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.onLongPress,
    this.badge = false,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, size: 21, color: color),
              if (badge)
                Positioned(
                  right: -1,
                  top: -1,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE0A93B),
                      shape: BoxShape.circle,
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
