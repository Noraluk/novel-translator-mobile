import 'package:novel_translator_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';

abstract interface class AuthRepository {
  Future<AuthSession> signInWithSocial(SocialProvider provider);

  Future<void> signOut();

  Future<void> clearSession();

  Future<AuthSession?> refreshSession();

  Future<AuthSession?> restoreSession();
}
