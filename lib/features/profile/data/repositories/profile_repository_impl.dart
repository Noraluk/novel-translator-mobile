import 'package:novel_translator_mobile/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:novel_translator_mobile/features/profile/domain/entities/profile_user.dart';
import 'package:novel_translator_mobile/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<ProfileUser> fetchMe() async => (await _remote.fetchMe()).toEntity();
}
