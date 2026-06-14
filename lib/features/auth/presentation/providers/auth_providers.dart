import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:novel_translator_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:novel_translator_mobile/features/auth/data/datasources/social_auth_datasource.dart';
import 'package:novel_translator_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:novel_translator_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:novel_translator_mobile/features/auth/domain/usecases/sign_in_with_social.dart';
import 'package:novel_translator_mobile/features/auth/domain/usecases/sign_out.dart';

final _socialAuthDataSourceProvider = Provider<SocialAuthDataSource>(
  (ref) => SocialAuthDataSourceImpl(),
);

final _authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final _authLocalDataSourceProvider = Provider<AuthLocalDataSource>(
  (ref) => AuthLocalDataSourceImpl(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    social: ref.watch(_socialAuthDataSourceProvider),
    remote: ref.watch(_authRemoteDataSourceProvider),
    local: ref.watch(_authLocalDataSourceProvider),
  ),
);

final signInWithSocialProvider = Provider(
  (ref) => SignInWithSocial(ref.watch(authRepositoryProvider)),
);

final signOutProvider = Provider(
  (ref) => SignOut(ref.watch(authRepositoryProvider)),
);
