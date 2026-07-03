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
  Future<AuthSession?> restoreSession() async {
    final model = await _local.read();
    final expiresAt = model?.expiresAt;
    if (expiresAt != null && !expiresAt.isAfter(DateTime.now())) {
      await _local.clear();
      return null;
    }
    return model?.toEntity();
  }
}
