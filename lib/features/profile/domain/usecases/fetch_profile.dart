import 'package:novel_translator_mobile/features/profile/domain/entities/profile_user.dart';
import 'package:novel_translator_mobile/features/profile/domain/repositories/profile_repository.dart';

class FetchProfile {
  const FetchProfile(this._repository);

  final ProfileRepository _repository;

  Future<ProfileUser> call() => _repository.fetchMe();
}
