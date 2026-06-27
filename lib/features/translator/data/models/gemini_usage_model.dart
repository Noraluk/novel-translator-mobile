import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/gemini_usage.dart';

part 'gemini_usage_model.freezed.dart';
part 'gemini_usage_model.g.dart';

@freezed
abstract class UsageQuotaModel with _$UsageQuotaModel {
  const UsageQuotaModel._();

  const factory UsageQuotaModel({
    @Default(0) int used,
    @Default(0) int limit,
  }) = _UsageQuotaModel;

  factory UsageQuotaModel.fromJson(Map<String, dynamic> json) =>
      _$UsageQuotaModelFromJson(json);

  UsageQuota toEntity() => UsageQuota(used: used, limit: limit);
}

@freezed
abstract class GeminiUsageModel with _$GeminiUsageModel {
  const GeminiUsageModel._();

  const factory GeminiUsageModel({
    @Default('') String model,
    @Default(UsageQuotaModel()) UsageQuotaModel rpm,
    @Default(UsageQuotaModel()) UsageQuotaModel tpm,
    @Default(UsageQuotaModel()) UsageQuotaModel rpd,
  }) = _GeminiUsageModel;

  factory GeminiUsageModel.fromJson(Map<String, dynamic> json) =>
      _$GeminiUsageModelFromJson(json);

  GeminiUsage toEntity() => GeminiUsage(
    model: model,
    rpm: rpm.toEntity(),
    tpm: tpm.toEntity(),
    rpd: rpd.toEntity(),
  );
}
