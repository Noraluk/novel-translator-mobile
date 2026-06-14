import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:novel_translator_mobile/features/auth/data/models/auth_session_model.dart';

abstract interface class AuthLocalDataSource {
  Future<void> save(AuthSessionModel session);
  Future<AuthSessionModel?> read();
  Future<void> clear();
}

/// Persists the session JSON in the platform secure store (Keychain on iOS,
/// EncryptedSharedPreferences on Android).
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _sessionKey = 'auth_session';

  final FlutterSecureStorage _storage;

  @override
  Future<void> save(AuthSessionModel session) =>
      _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));

  @override
  Future<AuthSessionModel?> read() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null) return null;
    return AuthSessionModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> clear() => _storage.delete(key: _sessionKey);
}
