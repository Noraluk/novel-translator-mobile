import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_line_sdk/flutter_line_sdk.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';

const _googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

const _lineChannelId = String.fromEnvironment('LINE_CHANNEL_ID');

const _webAuthToken = String.fromEnvironment('AUTH_TOKEN');

String _generateNonce([int length = 32]) {
  const chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._';
  final rnd = Random.secure();
  return List.generate(length, (_) => chars[rnd.nextInt(chars.length)]).join();
}

String _sha256Hex(String input) =>
    sha256.convert(utf8.encode(input)).toString();

abstract interface class SocialAuthDataSource {
  Future<String> obtainToken(SocialProvider provider);

  Future<void> signOut();
}

class SocialAuthDataSourceImpl implements SocialAuthDataSource {
  SocialAuthDataSourceImpl();

  bool _googleInitialized = false;
  bool _lineInitialized = false;

  @override
  Future<String> obtainToken(SocialProvider provider) async {
    if (kIsWeb) {
      if (_webAuthToken.isEmpty) {
        throw const AuthException(
          'Web login needs a prepared Firebase token: set AUTH_TOKEN in '
          'config/app-config.json',
        );
      }
      return _webAuthToken;
    }

    switch (provider) {
      case SocialProvider.google:
        return _signInWithGoogle();
      case SocialProvider.facebook:
        return _signInWithFacebook();
      case SocialProvider.line:
        return _signInWithLine();
    }
  }

  Future<String> _signInWithGoogle() async {
    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(
          serverClientId: _googleServerClientId,
        );
        _googleInitialized = true;
      }

      final account = await GoogleSignIn.instance.authenticate();
      final googleIdToken = account.authentication.idToken;
      if (googleIdToken == null) {
        throw const AuthException('Google did not return an ID token');
      }

      final credential = GoogleAuthProvider.credential(idToken: googleIdToken);
      final userCred = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      final firebaseIdToken = await userCred.user?.getIdToken();
      if (firebaseIdToken == null) {
        throw const AuthException('Firebase did not return an ID token');
      }
      return firebaseIdToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const CancelledByUserException();
      }
      throw AuthException('Google sign-in failed: ${e.code.name}');
    } on FirebaseAuthException catch (e) {
      throw AuthException('Firebase sign-in failed: ${e.code}');
    }
  }

  Future<String> _signInWithFacebook() async {
    final result = await FacebookAuth.instance.login(
      permissions: const ['public_profile'],
    );

    switch (result.status) {
      case LoginStatus.cancelled:
        throw const CancelledByUserException();
      case LoginStatus.failed:
      case LoginStatus.operationInProgress:
        throw AuthException(
          'Facebook sign-in failed: ${result.message ?? result.status.name}',
        );
      case LoginStatus.success:
        final token = result.accessToken;
        if (token == null) {
          throw const AuthException('Facebook returned no access token');
        }
        try {
          final credential = FacebookAuthProvider.credential(token.tokenString);
          final userCred = await FirebaseAuth.instance.signInWithCredential(
            credential,
          );
          final firebaseIdToken = await userCred.user?.getIdToken();
          if (firebaseIdToken == null) {
            throw const AuthException('Firebase did not return an ID token');
          }
          return firebaseIdToken;
        } on FirebaseAuthException catch (e) {
          throw AuthException('Firebase sign-in failed: ${e.code}');
        }
    }
  }

  Future<String> _signInWithLine() async {
    try {
      if (!_lineInitialized) {
        await LineSDK.instance.setup(_lineChannelId);
        _lineInitialized = true;
      }

      final rawNonce = _generateNonce();
      final result = await LineSDK.instance.login(
        scopes: const ['profile', 'openid'],
        option: LoginOption(false, 'normal')
          ..idTokenNonce = _sha256Hex(rawNonce),
      );
      final lineIdToken = result.accessToken.idTokenRaw;
      if (lineIdToken == null) {
        throw const AuthException('LINE did not return an ID token');
      }

      final credential = OAuthProvider(
        'oidc.line',
      ).credential(idToken: lineIdToken, rawNonce: rawNonce);
      final userCred = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      final firebaseIdToken = await userCred.user?.getIdToken();
      if (firebaseIdToken == null) {
        throw const AuthException('Firebase did not return an ID token');
      }
      return firebaseIdToken;
    } on PlatformException catch (e) {
      final detail = '${e.code} ${e.message}'.toLowerCase();
      if (detail.contains('cancel')) throw const CancelledByUserException();
      throw AuthException('LINE sign-in failed: ${e.code}');
    } on FirebaseAuthException catch (e) {
      throw AuthException('LINE Firebase sign-in failed: ${e.code}');
    }
  }

  @override
  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await FacebookAuth.instance.logOut();
    await FirebaseAuth.instance.signOut();
  }
}
