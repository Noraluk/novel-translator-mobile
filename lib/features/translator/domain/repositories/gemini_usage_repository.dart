import 'package:novel_translator_mobile/features/translator/domain/entities/gemini_usage.dart';

abstract interface class GeminiUsageRepository {
  Future<GeminiUsage> fetchUsage();
}
