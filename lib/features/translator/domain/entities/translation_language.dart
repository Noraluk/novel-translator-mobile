enum TranslationLanguage {
  japanese,
  korean,
  chinese,
  thai;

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
