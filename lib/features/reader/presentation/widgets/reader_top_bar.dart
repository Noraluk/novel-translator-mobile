import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_palette.dart';

/// Transient confirmation shown on the copy button so the user knows which
/// clipboard action just succeeded (the Android system "copied" alert can't
/// tell copy from append, and we no longer show an in-app toast for it).
enum CopyFeedback { none, copied, appended }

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
    this.onTitleTap,
    this.copyFeedback = CopyFeedback.none,
  });

  final ReaderPalette palette;
  final String label;
  final String title;
  final VoidCallback onBack;
  final VoidCallback onCopy;
  final VoidCallback onAppendCopy;
  final VoidCallback onMore;
  final VoidCallback? onTitleTap;
  final CopyFeedback copyFeedback;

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
            child: _TitleButton(
              label: label,
              title: title,
              palette: palette,
              onTap: onTitleTap,
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: 'Copy chapter · long-press to append',
            child: _IconButton(
              icon: switch (copyFeedback) {
                CopyFeedback.copied => Icons.check_rounded,
                CopyFeedback.appended => Icons.playlist_add_check_rounded,
                CopyFeedback.none => Icons.content_copy_rounded,
              },
              color: copyFeedback == CopyFeedback.none
                  ? palette.icon
                  : const Color(0xFF8FBE8F),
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

class _TitleButton extends StatelessWidget {
  const _TitleButton({
    required this.label,
    required this.title,
    required this.palette,
    this.onTap,
  });

  final String label;
  final String title;
  final ReaderPalette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
    );

    if (onTap == null) return content;

    return Tooltip(
      message: 'Novel details',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: content,
        ),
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
