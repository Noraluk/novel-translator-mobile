import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_palette.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

class ReaderTopBar extends ConsumerWidget {
  const ReaderTopBar({
    super.key,
    required this.palette,
    required this.label,
    required this.title,
    required this.showTranslate,
    required this.onBack,
    required this.onMore,
  });

  final ReaderPalette palette;
  final String label;
  final String title;
  final bool showTranslate;
  final VoidCallback onBack;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translating = ref.watch(translateTitlesProvider);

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
          if (showTranslate) ...[
            const SizedBox(width: 6),
            _TranslateButton(
              palette: palette,
              active: translating,
              onTap: () => ref.read(translateTitlesProvider.notifier).toggle(),
            ),
            const SizedBox(width: 6),
          ] else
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

class _TranslateButton extends StatelessWidget {
  const _TranslateButton({
    required this.palette,
    required this.active,
    required this.onTap,
  });

  final ReaderPalette palette;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = active ? palette.accent : palette.accent.withValues(alpha: 0.16);
    final fg = active ? palette.onAccent : palette.accent;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(Icons.translate_rounded, size: 20, color: fg),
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
    this.badge = false,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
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
