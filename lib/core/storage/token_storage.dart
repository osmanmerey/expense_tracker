// lib/core/storage/token_storage.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the JWT and the authenticated user profile fields.
///
/// Secrets stay in [FlutterSecureStorage] (never Hive). An in-memory copy is
/// kept so callers can read the session synchronously after [init].
class TokenStorage {
  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'auth_user_id';
  static const _emailKey = 'auth_email';

  final FlutterSecureStorage _storage;

  String? _token;
  String? _userId;
  String? _email;

  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> init() async {
    _token = await _storage.read(key: _tokenKey);
    _userId = await _storage.read(key: _userIdKey);
    _email = await _storage.read(key: _emailKey);
  }

  String? get token => _token;
  String? get userId => _userId;
  String? get email => _email;

  Future<void> saveSession({
    required String token,
    required String userId,
    String? email,
  }) async {
    _token = token;
    _userId = userId;
    _email = email?.trim().isEmpty == true ? null : email?.trim();
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userIdKey, value: userId);
    if (_email != null) {
      await _storage.write(key: _emailKey, value: _email);
    } else {
      await _storage.delete(key: _emailKey);
    }
  }

  Future<void> clear() async {
    _token = null;
    _userId = null;
    _email = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _emailKey);
  }
}
