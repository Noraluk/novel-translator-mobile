import 'package:novel_translator_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';
import 'package:novel_translator_mobile/features/auth/domain/repositories/auth_repository.dart';

class SignInWithSocial {
  const SignInWithSocial(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call(SocialProvider provider) =>
      _repository.signInWithSocial(provider);
}
