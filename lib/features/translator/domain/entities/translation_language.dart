/// Languages the translator feature can handle.
///
/// Pure domain — deliberately decoupled from ML Kit's `TranslateLanguage`.
/// The mapping to the underlying engine lives in the data layer so the domain
/// never imports `google_mlkit_translation`.
enum TranslationLanguage {
  japanese,
  korean,
  chinese,
  thai;

  /// Maps an API language code/name (e.g. 'ja', 'ko', 'zh') to a
  /// [TranslationLanguage]. Unknown or empty values fall back to [japanese].
  static TranslationLanguage fromCode(String? code) {
    switch (code?.trim().toLowerCase()) {
      case 'ko' || 'kr' || 'korean':
        return TranslationLanguage.korean;
      case 'zh' || 'zh-cn' || 'zh-hans' || 'zh-hant' || 'cn' || 'chinese':
        return TranslationLanguage.chinese;
      case 'th' || 'thai':
        return TranslationLanguage.thai;
      case 'ja' || 'jp' || 'japanese':
      default:
        return TranslationLanguage.japanese;
    }
  }
}
