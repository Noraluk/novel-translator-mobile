import 'package:novel_translator_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:novel_translator_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:novel_translator_mobile/features/auth/data/datasources/social_auth_datasource.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';
import 'package:novel_translator_mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required SocialAuthDataSource social,
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  }) : _social = social,
       _remote = remote,
       _local = local;

  final SocialAuthDataSource _social;
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<AuthSession> signInWithSocial(SocialProvider provider) async {
    final providerToken = await _social.obtainToken(provider);

    final model = await _remote.exchangeSocialToken(
      providerToken: providerToken,
    );
    await _local.save(model);
    return model.toEntity();
  }

  @override
  Future<void> signOut() async {
    try {
      await _remote.logout();
    } catch (_) {
      // Keep logout local-first from the user's perspective even if the
      // server-side session is already gone or the network is unavailable.
    } finally {
      try {
        await _social.signOut();
      } finally {
        await _local.clear();
      }
    }
  }

  @override
  Future<void> clearSession() => _local.clear();

  @override
  Future<AuthSession?> refreshSession() async {
    final model = await _local.read();
    final refreshToken = model?.refreshToken;
    if (model == null || refreshToken == null || refreshToken.isEmpty) {
      await _local.clear();
      return null;
    }

    try {
      final refreshed = await _remote.refreshToken(refreshToken: refreshToken);
      final refreshedModel = model.copyWith(
        accessToken: refreshed.accessToken,
        refreshToken: refreshed.refreshToken,
        expiresAt: refreshed.expiresAt,
      );
      await _local.save(refreshedModel);
      return refreshedModel.toEntity();
    } catch (_) {
      await _local.clear();
      return null;
    }
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final model = await _local.read();
    if (model == null) return null;

    final expiresAt = model.expiresAt;
    if (expiresAt != null && !expiresAt.isAfter(DateTime.now())) {
      return refreshSession();
    }
    return model.toEntity();
  }
}
