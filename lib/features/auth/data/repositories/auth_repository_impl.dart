import 'package:firebase_auth/firebase_auth.dart';
import 'package:novel_translator_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:novel_translator_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:novel_translator_mobile/features/auth/data/datasources/social_auth_datasource.dart';
import 'package:novel_translator_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:novel_translator_mobile/features/auth/data/models/auth_user_model.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';
import 'package:novel_translator_mobile/features/auth/domain/repositories/auth_repository.dart';

/// TODO(auth): TEMPORARY — bypass the backend so Google + Firebase login can be
/// tested before `/auth/social` exists. Set to false (and delete the bypass
/// branch) once the backend endpoint is live.
const _bypassBackend = true;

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

    // TODO(auth): remove this branch once the backend verifies the token.
    if (_bypassBackend) {
      final u = FirebaseAuth.instance.currentUser;
      final model = AuthSessionModel(
        accessToken: providerToken,
        user: AuthUserModel(
          id: u?.uid ?? 'unknown',
          displayName: u?.displayName ?? u?.email ?? 'Reader',
          email: u?.email,
          avatarUrl: u?.photoURL,
        ),
      );
      await _local.save(model);
      return model.toEntity();
    }

    final model = await _remote.exchangeSocialToken(
      provider: provider,
      providerToken: providerToken,
    );
    await _local.save(model);
    return model.toEntity();
  }

  @override
  Future<void> signOut() async {
    await _social.signOut();
    await _local.clear();
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final model = await _local.read();
    return model?.toEntity();
  }
}
