import 'package:flutter/material.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/reader/presentation/providers/reader_settings_provider.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_palette.dart';

class ReaderBottomBar extends StatelessWidget {
  const ReaderBottomBar({
    super.key,
    required this.palette,
    required this.mode,
    required this.progress,
    required this.showFavourite,
    required this.isFavourite,
    required this.hasPrev,
    required this.hasNext,
    required this.onPrev,
    required this.onNext,
    required this.onToc,
    required this.onToggleTheme,
    required this.onToggleFavourite,
  });

  final ReaderPalette palette;
  final ReaderMode mode;
  final double progress;
  final bool showFavourite;
  final bool isFavourite;
  final bool hasPrev;
  final bool hasNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToc;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: palette.barColor,
        border: Border(top: BorderSide(color: palette.divider)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        8 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  '${(clamped * 100).round()}%',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w700,
                    color: palette.titleText,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: clamped,
                    minHeight: 4,
                    backgroundColor: palette.progressTrack,
                    color: palette.progressFill,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavButton(
                palette: palette,
                icon: Icons.chevron_left_rounded,
                label: 'Prev',
                enabled: hasPrev,
                onTap: onPrev,
              ),
              _ToolButton(
                palette: palette,
                icon: Icons.format_list_bulleted_rounded,
                onTap: onToc,
              ),
              _ToolButton(
                palette: palette,
                icon: mode == ReaderMode.dark
                    ? Icons.wb_sunny_rounded
                    : Icons.nightlight_round,
                onTap: onToggleTheme,
              ),
              if (showFavourite)
                _ToolButton(
                  palette: palette,
                  icon: isFavourite
                      ? Icons.favorite
                      : Icons.favorite_border_rounded,
                  color: isFavourite ? const Color(0xFFE38B98) : null,
                  onTap: onToggleFavourite,
                )
              else
                const _ToolSpacer(),
              _NavButton(
                palette: palette,
                icon: Icons.chevron_right_rounded,
                label: 'Next',
                trailingIcon: true,
                enabled: hasNext,
                onTap: onNext,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolSpacer extends StatelessWidget {
  const _ToolSpacer();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(dimension: 42);
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.palette,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.trailingIcon = false,
  });

  final ReaderPalette palette;
  final IconData icon;
  final String label;
  final bool enabled;
  final bool trailingIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled
        ? palette.titleText
        : palette.muted.withValues(alpha: 0.5);
    final text = Text(
      label,
      style: TextStyle(
        fontSize: AppFontSizes.body,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: trailingIcon
                ? [text, Icon(icon, size: 22, color: color)]
                : [Icon(icon, size: 22, color: color), text],
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.palette,
    required this.icon,
    required this.onTap,
    this.color,
  });

  final ReaderPalette palette;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 22, color: color ?? palette.icon),
        ),
      ),
    );
  }
}
