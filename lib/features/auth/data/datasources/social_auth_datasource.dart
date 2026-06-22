import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_line_sdk/flutter_line_sdk.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';

/// Web OAuth client id (client_type 3 from google-services.json), required on
/// Android so Google returns an ID token. Supplied via --dart-define-from-file
/// (config/app-config.json) so project config stays out of VCS.
const _googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

/// LINE Login channel id (LINE Developers console), used by the native SDK.
const _lineChannelId = String.fromEnvironment('LINE_CHANNEL_ID');

/// TEMPORARY (web only): a prepared Firebase ID token supplied at build time
/// (AUTH_TOKEN in config/app-config.json). The native social SDKs aren't wired
/// up for web, so on web we skip the provider flow and forward this token to
/// the backend exactly as if it came from a provider. Remove once web social
/// login is implemented properly.
const _webAuthToken = String.fromEnvironment('AUTH_TOKEN');

/// Random URL-safe string used as an OIDC nonce.
String _generateNonce([int length = 32]) {
  const chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._';
  final rnd = Random.secure();
  return List.generate(length, (_) => chars[rnd.nextInt(chars.length)]).join();
}

String _sha256Hex(String input) =>
    sha256.convert(utf8.encode(input)).toString();

abstract interface class SocialAuthDataSource {
  /// Runs the provider flow + Firebase sign-in, returning the Firebase ID
  /// token to forward to our backend.
  ///
  /// Throws [CancelledByUserException] if the user dismisses the dialog,
  /// or [AuthException] on any other provider/Firebase error.
  Future<String> obtainToken(SocialProvider provider);

  Future<void> signOut();
}

class SocialAuthDataSourceImpl implements SocialAuthDataSource {
  SocialAuthDataSourceImpl();

  bool _googleInitialized = false;
  bool _lineInitialized = false;

  @override
  Future<String> obtainToken(SocialProvider provider) async {
    // TEMPORARY: on web the native social SDKs aren't wired up, so skip the
    // provider flow entirely and use the prepared Firebase token instead.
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
      debugPrint('[google] serverClientId set? ${_googleServerClientId.isNotEmpty}');
      if (!_googleInitialized) {
        debugPrint('[google] initialize...');
        await GoogleSignIn.instance.initialize(
          serverClientId: _googleServerClientId,
        );
        _googleInitialized = true;
      }

      debugPrint('[google] authenticate (account picker)...');
      final account = await GoogleSignIn.instance.authenticate();
      debugPrint('[google] picked: ${account.email}');
      final googleIdToken = account.authentication.idToken;
      debugPrint('[google] got google idToken? ${googleIdToken != null}');
      if (googleIdToken == null) {
        throw const AuthException('Google did not return an ID token');
      }

      final credential = GoogleAuthProvider.credential(idToken: googleIdToken);
      debugPrint('[google] firebase signInWithCredential...');
      final userCred = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      debugPrint('[google] firebase uid: ${userCred.user?.uid}');

      final firebaseIdToken = await userCred.user?.getIdToken();
      debugPrint('[google] got firebase idToken? ${firebaseIdToken != null}');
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

  /// Uses the Facebook native SDK (required by Facebook's TOS on iOS — the
  /// generic Firebase OAuth provider is rejected). The FB access token is
  /// exchanged for a Firebase credential.
  Future<String> _signInWithFacebook() async {
    // Only public_profile by default — `email` needs the permission enabled in
    // the Facebook app console, otherwise it errors with "invalid scopes: email".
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

  /// Native LINE app login: the LINE SDK opens the LINE app (or its web
  /// fallback) and returns a LINE OIDC ID token, which we exchange for a
  /// Firebase credential against the `oidc.line` provider — no web redirect.
  Future<String> _signInWithLine() async {
    try {
      if (!_lineInitialized) {
        await LineSDK.instance.setup(_lineChannelId);
        _lineInitialized = true;
      }

      // OIDC nonce (Apple-style): send sha256(rawNonce) to LINE so it embeds
      // it in the id_token; hand the rawNonce to Firebase, which hashes and
      // compares. Firebase's OIDC provider requires this.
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
      // LINE SDK throws this on user-cancel (code/message varies by platform).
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
