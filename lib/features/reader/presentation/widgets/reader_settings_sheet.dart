import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/reader/presentation/providers/reader_settings_provider.dart';
import 'package:novel_translator_mobile/features/reader/presentation/widgets/reader_palette.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/gemini_usage.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

class ReaderSettingsSheet extends ConsumerWidget {
  const ReaderSettingsSheet({super.key, required this.showGeminiUsage});

  final bool showGeminiUsage;

  static Future<void> show(
    BuildContext context, {
    required bool showGeminiUsage,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ReaderSettingsSheet(showGeminiUsage: showGeminiUsage),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    final palette = ReaderPalette.of(settings.mode);

    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: palette.muted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel(palette: palette, text: 'Display'),
          const SizedBox(height: 16),
          _Row(
            palette: palette,
            label: 'Font size',
            control: _FontSizeStepper(
              palette: palette,
              valueLabel: '${settings.bodyFontSize}px',
              onMinus: notifier.decreaseFont,
              onPlus: notifier.increaseFont,
            ),
          ),
          const SizedBox(height: 18),
          _Row(
            palette: palette,
            label: 'Font',
            control: _FontToggle(
              palette: palette,
              font: settings.font,
              onChanged: notifier.setFont,
            ),
          ),
          if (showGeminiUsage) ...[
            const SizedBox(height: 22),
            Divider(height: 1, thickness: 1, color: palette.divider),
            const SizedBox(height: 18),
            _GeminiUsagePanel(palette: palette),
          ],
        ],
      ),
    );
  }
}

class _GeminiUsagePanel extends ConsumerWidget {
  const _GeminiUsagePanel({required this.palette});

  final ReaderPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usageAsync = ref.watch(geminiUsageProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.bolt_rounded, size: 20, color: palette.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gemini API usage',
                    style: TextStyle(
                      fontSize: AppFontSizes.displaySubheading,
                      fontWeight: FontWeight.w800,
                      color: palette.titleText,
                    ),
                  ),
                  usageAsync.maybeWhen(
                    data: (u) => Text(
                      u.model,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption,
                        color: palette.muted,
                      ),
                    ),
                    orElse: () => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        usageAsync.when(
          loading: () => _StatusLine(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                color: palette.accent,
                strokeWidth: 2,
              ),
            ),
          ),
          error: (_, _) => _StatusLine(
            child: Text(
              "Couldn't load usage",
              style: TextStyle(
                fontSize: AppFontSizes.caption,
                color: palette.muted,
              ),
            ),
          ),
          data: (u) => Column(
            children: [
              _UsageBar(
                palette: palette,
                code: 'RPM',
                caption: 'requests / min',
                quota: u.rpm,
              ),
              const SizedBox(height: 14),
              _UsageBar(
                palette: palette,
                code: 'TPM',
                caption: 'tokens / min',
                quota: u.tpm,
              ),
              const SizedBox(height: 14),
              _UsageBar(
                palette: palette,
                code: 'RPD',
                caption: 'requests / day',
                quota: u.rpd,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 40, child: Center(child: child));
  }
}

class _UsageBar extends StatelessWidget {
  const _UsageBar({
    required this.palette,
    required this.code,
    required this.caption,
    required this.quota,
  });

  final ReaderPalette palette;
  final String code;
  final String caption;
  final UsageQuota quota;

  static String _fmt(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  Color get _color {
    final f = quota.fraction;
    if (f >= 0.9) return const Color(0xFFD9534F);
    if (f >= 0.7) return const Color(0xFFE0A93B);
    return palette.accent;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              code,
              style: TextStyle(
                fontSize: AppFontSizes.body,
                fontWeight: FontWeight.w800,
                color: palette.titleText,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                caption,
                style: TextStyle(
                  fontSize: AppFontSizes.subText,
                  color: palette.muted,
                ),
              ),
            ),
            Text(
              '${_fmt(quota.used)} ',
              style: TextStyle(
                fontSize: AppFontSizes.body,
                fontWeight: FontWeight.w800,
                color: palette.titleText,
              ),
            ),
            Text(
              '/ ${_fmt(quota.limit)}',
              style: TextStyle(
                fontSize: AppFontSizes.caption,
                color: palette.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: quota.fraction,
            minHeight: 5,
            backgroundColor: palette.progressTrack,
            color: _color,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.palette, required this.text});

  final ReaderPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: AppFontSizes.eyebrow,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: palette.muted,
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.palette,
    required this.label,
    required this.control,
  });

  final ReaderPalette palette;
  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppFontSizes.displaySubheading,
              fontWeight: FontWeight.w600,
              color: palette.titleText,
            ),
          ),
        ),
        control,
      ],
    );
  }
}

class _FontSizeStepper extends StatelessWidget {
  const _FontSizeStepper({
    required this.palette,
    required this.valueLabel,
    required this.onMinus,
    required this.onPlus,
  });

  final ReaderPalette palette;
  final String valueLabel;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            palette: palette,
            onTap: onMinus,
            child: Text(
              'A',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 52),
            alignment: Alignment.center,
            child: Text(
              valueLabel,
              style: TextStyle(
                fontSize: AppFontSizes.displaySubheading,
                fontWeight: FontWeight.w700,
                color: palette.titleText,
              ),
            ),
          ),
          _StepButton(
            palette: palette,
            onTap: onPlus,
            child: Text(
              'A',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.palette,
    required this.onTap,
    required this.child,
  });

  final ReaderPalette palette;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 44,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _FontToggle extends StatelessWidget {
  const _FontToggle({
    required this.palette,
    required this.font,
    required this.onChanged,
  });

  final ReaderPalette palette;
  final ReaderFont font;
  final ValueChanged<ReaderFont> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Chip(
          palette: palette,
          label: 'Serif',
          fontFamily: 'serif',
          selected: font == ReaderFont.serif,
          onTap: () => onChanged(ReaderFont.serif),
        ),
        const SizedBox(width: 8),
        _Chip(
          palette: palette,
          label: 'Sans',
          fontFamily: null,
          selected: font == ReaderFont.sans,
          onTap: () => onChanged(ReaderFont.sans),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.palette,
    required this.label,
    required this.fontFamily,
    required this.selected,
    required this.onTap,
  });

  final ReaderPalette palette;
  final String label;
  final String? fontFamily;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? palette.accent : palette.accent.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: AppFontSizes.displaySubheading,
              fontWeight: FontWeight.w700,
              color: selected ? palette.onAccent : palette.titleText,
            ),
          ),
        ),
      ),
    );
  }
}
