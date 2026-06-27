import 'package:novel_translator_mobile/features/translator/data/datasources/gemini_usage_remote_datasource.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/gemini_usage.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/gemini_usage_repository.dart';

class GeminiUsageRepositoryImpl implements GeminiUsageRepository {
  const GeminiUsageRepositoryImpl(this._remote);
  final GeminiUsageRemoteDataSource _remote;

  @override
  Future<GeminiUsage> fetchUsage() async {
    final model = await _remote.fetchUsage();
    return model.toEntity();
  }
}
