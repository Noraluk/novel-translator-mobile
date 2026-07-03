import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';
import 'package:novel_translator_mobile/features/auth/presentation/providers/auth_providers.dart';

class GuestModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void enter() => state = true;
  void exit() => state = false;
}

final guestModeProvider = NotifierProvider<GuestModeNotifier, bool>(
  GuestModeNotifier.new,
);

class AuthController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    ref.listen<int>(authInvalidTokenSignalProvider, (previous, next) {
      if (previous == null || previous == next) return;
      _clearInvalidSession();
    });

    final session = await ref.read(authRepositoryProvider).restoreSession();
    if (session != null) {
      ref.read(authTokenProvider.notifier).set(session.accessToken);
    }
    return session?.user;
  }

  Future<void> signIn(SocialProvider provider) async {
    state = await AsyncValue.guard(() async {
      final session = await ref.read(signInWithSocialProvider)(provider);
      ref.read(authTokenProvider.notifier).set(session.accessToken);
      ref.read(guestModeProvider.notifier).exit();
      return session.user;
    });
  }

  void continueAsGuest() {
    ref.read(authTokenProvider.notifier).clear();
    ref.read(guestModeProvider.notifier).enter();
    state = const AsyncData(null);
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    try {
      await ref.read(signOutProvider)();
    } finally {
      ref.read(authTokenProvider.notifier).clear();
      ref.read(guestModeProvider.notifier).exit();
      state = const AsyncData(null);
    }
  }

  Future<void> _clearInvalidSession() async {
    final session = await ref.read(authRepositoryProvider).refreshSession();
    if (session != null) {
      ref.read(authTokenProvider.notifier).set(session.accessToken);
      ref.read(guestModeProvider.notifier).exit();
      state = AsyncData(session.user);
      return;
    }

    state = const AsyncData(null);
    ref.read(authTokenProvider.notifier).clear();
    ref.read(guestModeProvider.notifier).exit();
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthUser?>(
  AuthController.new,
);
