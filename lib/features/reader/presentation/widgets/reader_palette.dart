import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/features/reader/presentation/providers/reader_settings_provider.dart';

class ReaderPalette {
  const ReaderPalette({
    required this.background,
    required this.barColor,
    required this.bodyText,
    required this.titleText,
    required this.muted,
    required this.icon,
    required this.divider,
    required this.accent,
    required this.onAccent,
    required this.progressFill,
    required this.progressTrack,
    required this.overlayStyle,
  });

  final Color background;
  final Color barColor;
  final Color bodyText;
  final Color titleText;
  final Color muted;
  final Color icon;
  final Color divider;
  final Color accent;
  final Color onAccent;
  final Color progressFill;
  final Color progressTrack;
  final SystemUiOverlayStyle overlayStyle;

  static final ReaderPalette light = ReaderPalette(
    background: Color(0xFFFFFFFF),
    barColor: Color(0xFFF5F2E2),
    bodyText: Color(0xFF3B3A33),
    titleText: Color(0xFF24231D),
    muted: Color(0xFF9A9789),
    icon: Color(0xFF54524A),
    divider: Color(0x14000000),
    accent: Color(0xFF6FB089),
    onAccent: Colors.white,
    progressFill: Color(0xFF6FB089),
    progressTrack: Color(0x1A000000),
    overlayStyle: SystemUiOverlayStyle.dark.copyWith(
      systemNavigationBarColor: AppColors.deepgreen,
      systemNavigationBarDividerColor: AppColors.deepgreen,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  static final ReaderPalette dark = ReaderPalette(
    background: Color(0xFF111114),
    barColor: Color(0xFF1A1A1F),
    bodyText: Color(0xFFC9C8CF),
    titleText: Color(0xFFF2F2F4),
    muted: Color(0xFF85858E),
    icon: Color(0xFFB7B7BE),
    divider: Color(0x1FFFFFFF),
    accent: Color(0xFF5BC2D9),
    onAccent: Color(0xFF06222A),
    progressFill: Color(0xFFE8E8EC),
    progressTrack: Color(0x24FFFFFF),
    overlayStyle: SystemUiOverlayStyle.light.copyWith(
      systemNavigationBarColor: Color(0xFF050507),
      systemNavigationBarDividerColor: Color(0xFF050507),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  static ReaderPalette of(ReaderMode mode) =>
      mode == ReaderMode.dark ? dark : light;
}
