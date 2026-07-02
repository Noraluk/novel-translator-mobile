import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';
import 'package:novel_translator_mobile/features/auth/presentation/providers/auth_providers.dart';

class AuthController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    final session = await ref.read(authRepositoryProvider).restoreSession();
    if (session != null) {
      ref.read(authTokenProvider.notifier).set(session.accessToken);
    }
    return session?.user;
  }

  Future<void> signIn(SocialProvider provider) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref.read(signInWithSocialProvider)(provider);
      ref.read(authTokenProvider.notifier).set(session.accessToken);
      return session.user;
    });
  }

  Future<void> signOut() async {
    state = const AsyncData(null);
    ref.read(authTokenProvider.notifier).clear();
    try {
      await ref.read(signOutProvider)();
    } finally {
      ref.read(authTokenProvider.notifier).clear();
    }
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthUser?>(
  AuthController.new,
);
