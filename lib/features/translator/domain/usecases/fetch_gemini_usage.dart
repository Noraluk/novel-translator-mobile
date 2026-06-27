import 'package:novel_translator_mobile/features/translator/domain/entities/gemini_usage.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/gemini_usage_repository.dart';

class FetchGeminiUsage {
  const FetchGeminiUsage(this.repository);

  final GeminiUsageRepository repository;

  Future<GeminiUsage> call() => repository.fetchUsage();
}
