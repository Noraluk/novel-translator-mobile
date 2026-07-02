import 'package:novel_translator_mobile/features/profile/domain/entities/profile_user.dart';

abstract interface class ProfileRepository {
  Future<ProfileUser> fetchMe();
}
