import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:novel_translator_mobile/features/auth/domain/entities/auth_user.dart';

part 'auth_user_model.freezed.dart';
part 'auth_user_model.g.dart';

@freezed
abstract class AuthUserModel with _$AuthUserModel {
  const AuthUserModel._();

  const factory AuthUserModel({
    required String id,
    @JsonKey(name: 'display_name') required String displayName,
    String? email,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
  }) = _AuthUserModel;

  factory AuthUserModel.fromJson(Map<String, dynamic> json) =>
      _$AuthUserModelFromJson(json);

  AuthUser toEntity() => AuthUser(
    id: id,
    displayName: displayName,
    email: email,
    avatarUrl: avatarUrl,
  );
}
