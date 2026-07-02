import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:novel_translator_mobile/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:novel_translator_mobile/features/profile/domain/entities/profile_user.dart';
import 'package:novel_translator_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:novel_translator_mobile/features/profile/domain/usecases/fetch_profile.dart';

final _profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>(
  (ref) => ProfileRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(ref.watch(_profileRemoteDataSourceProvider)),
);

final fetchProfileProvider = Provider(
  (ref) => FetchProfile(ref.watch(profileRepositoryProvider)),
);

final profileProvider = FutureProvider.autoDispose<ProfileUser>(
  (ref) => ref.watch(fetchProfileProvider)(),
);
