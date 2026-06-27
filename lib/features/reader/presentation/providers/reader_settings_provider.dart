import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_fonts.dart';

enum ReaderMode { light, dark }

enum ReaderFont { serif, sans }

class ReaderSettings {
  const ReaderSettings({
    this.mode = ReaderMode.light,
    this.font = ReaderFont.serif,
    this.fontScale = 1.0,
    this.lineHeight = 1.9,
  });

  final ReaderMode mode;
  final ReaderFont font;
  final double fontScale;
  final double lineHeight;

  bool get isDark => mode == ReaderMode.dark;

  String get fontFamily =>
      font == ReaderFont.sans ? AppFonts.plusJakartaSans : 'serif';

  int get bodyFontSize => (AppFontSizes.serifReaderBody * fontScale).round();

  ReaderSettings copyWith({
    ReaderMode? mode,
    ReaderFont? font,
    double? fontScale,
    double? lineHeight,
  }) {
    return ReaderSettings(
      mode: mode ?? this.mode,
      font: font ?? this.font,
      fontScale: fontScale ?? this.fontScale,
      lineHeight: lineHeight ?? this.lineHeight,
    );
  }
}

class ReaderSettingsNotifier extends Notifier<ReaderSettings> {
  static const double minFontScale = 0.82; // ~14px
  static const double maxFontScale = 1.65; // ~28px
  static const double _step = 1 / AppFontSizes.serifReaderBody; // ~1px

  @override
  ReaderSettings build() => const ReaderSettings();

  void toggleMode() {
    state = state.copyWith(
      mode: state.isDark ? ReaderMode.light : ReaderMode.dark,
    );
  }

  void setMode(ReaderMode mode) => state = state.copyWith(mode: mode);

  void setFont(ReaderFont font) => state = state.copyWith(font: font);

  void increaseFont() => _setFontScale(state.fontScale + _step);
  void decreaseFont() => _setFontScale(state.fontScale - _step);

  void _setFontScale(double value) {
    state = state.copyWith(
      fontScale: value.clamp(minFontScale, maxFontScale),
    );
  }
}

final readerSettingsProvider =
    NotifierProvider<ReaderSettingsNotifier, ReaderSettings>(
      ReaderSettingsNotifier.new,
    );
