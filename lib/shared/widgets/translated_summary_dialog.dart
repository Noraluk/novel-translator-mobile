import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

/// Opens a centered modal showing [text] translated to Thai. Used for novel
/// summaries — tap to read the full synopsis in Thai regardless of the inline
/// translate toggle. [sourceLanguage] is the API language code (e.g. 'ja').
///
/// Lives in `shared/` so features can trigger it without importing the
/// translator feature's presentation directly.
Future<void> showTranslatedSummary(
  BuildContext context, {
  required String text,
  String? sourceLanguage,
}) {
  final from = TranslationLanguage.fromCode(sourceLanguage);
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (dialogContext) {
      final maxHeight = MediaQuery.of(dialogContext).size.height * 0.7;
      return Dialog(
        backgroundColor: Colors.white,
        elevation: 12,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 440, maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(from: from, onClose: () => Navigator.pop(dialogContext)),
              const Divider(height: 1, thickness: 1, color: Color(0xFFEFEFE9)),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                  child: _TranslatedSummaryView(text: text, from: from),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

String _sourceLabel(TranslationLanguage l) => switch (l) {
      TranslationLanguage.japanese => 'ญี่ปุ่น',
      TranslationLanguage.korean => 'เกาหลี',
      TranslationLanguage.chinese => 'จีน',
      TranslationLanguage.thai => 'ไทย',
    };

class _Header extends StatelessWidget {
  const _Header({required this.from, required this.onClose});

  final TranslationLanguage from;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isThai = from == TranslationLanguage.thai;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
      color: AppColors.sage.withValues(alpha: 0.10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.deepgreen,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.translate, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'เรื่องย่อ',
                  style: TextStyle(
                    fontSize: AppFontSizes.displaySection,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isThai ? 'ต้นฉบับ' : '${_sourceLabel(from)} → ไทย',
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepgreen,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, color: AppColors.muted),
            tooltip: 'ปิด',
          ),
        ],
      ),
    );
  }
}

class _TranslatedSummaryView extends ConsumerWidget {
  const _TranslatedSummaryView({required this.text, required this.from});

  final String text;
  final TranslationLanguage from;

  static const TextStyle _bodyStyle = TextStyle(
    fontSize: AppFontSizes.body,
    height: 1.6,
    color: Colors.black87,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Already Thai (or nothing to translate) → show as-is.
    if (from == TranslationLanguage.thai || text.trim().isEmpty) {
      return Text(text, style: _bodyStyle);
    }

    return ref.watch(cachedTranslationProvider((text: text, from: from))).when(
          data: (thai) => Text(thai.isEmpty ? text : thai, style: _bodyStyle),
          loading: () => const _LoadingState(),
          // Translation failed → fall back to the original so the user still
          // sees the summary.
          error: (_, _) => Text(
            text,
            style: _bodyStyle.copyWith(color: AppColors.muted),
          ),
        );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppColors.sage,
            ),
          ),
          SizedBox(width: 12),
          Text(
            'กำลังแปลเป็นไทย…',
            style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
