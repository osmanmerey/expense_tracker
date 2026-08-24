<<<<<<< HEAD
import 'dart:convert';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/problem_details.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/models/forgot_password_result.dart';
import '../../domain/repositories/i_auth_repository.dart';

class ApiAuthRepository implements IAuthRepository {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  ApiAuthRepository(this._apiClient, this._tokenStorage);
=======
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Proje ismin farklıysa (expense_tracker yerine) burayı güncellemeyi unutma:
import 'package:expense_tracker/constants.dart';
import 'package:expense_tracker/features/auth/domain/repositories/i_auth_repository.dart';

class ApiAuthRepository implements IAuthRepository {
  final Dio _dio = Dio();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _tokenKey = 'jwt_token';
  static const String _userIdKey = 'user_id';

  String? _currentUserId;

  @override
  String? getCurrentUserId() {
    return _currentUserId;
  }

  Future<void> init() async {
    _currentUserId = await _secureStorage.read(key: _userIdKey);
  }
>>>>>>> fa192d73efcf438167cbd826c1dfbd46a3630d43

  @override
  Future<String> login(String email, String password) async {
    try {
<<<<<<< HEAD
      final response = await _apiClient.post(
        '/auth/login',
        {'email': email, 'password': password},
        auth: false,
      );

      if (response.statusCode != 200) {
        final error = appExceptionFromResponse(response);
        logAppException('ApiAuthRepository.login', error);
        throw error;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;
      final userId = user['id'].toString();
      final userEmail = (user['email'] as String?)?.trim();
      final userRole = (user['role'] as String?)?.trim();

      await _tokenStorage.saveSession(
        token: token,
        userId: userId,
        email: userEmail,
        role: userRole,
      );
      return userId;
    } on AppException {
      rethrow;
    } catch (e) {
      final error = appExceptionFromError(e);
      logAppException('ApiAuthRepository.login', error);
      throw error;
=======
      final response = await _dio.post(
        '${ApiConstants.baseUrl}/Auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final token = response.data['token'];
        final userId = response.data['userId'] ?? email;

        await _secureStorage.write(key: _tokenKey, value: token);
        await _secureStorage.write(key: _userIdKey, value: userId);

        _currentUserId = userId;
        return userId;
      } else {
        throw Exception('Giriş bilgileri hatalı.');
      }
    } catch (e) {
      throw Exception('Bağlantı hatası: $e');
>>>>>>> fa192d73efcf438167cbd826c1dfbd46a3630d43
    }
  }

  @override
  Future<String> register(String email, String password) async {
<<<<<<< HEAD
    final name = email.contains('@') ? email.split('@').first : email;

    try {
      final response = await _apiClient.post(
        '/auth/register',
        {'name': name, 'email': email, 'password': password},
        auth: false,
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        final error = appExceptionFromResponse(response);
        logAppException('ApiAuthRepository.register', error);
        throw error;
      }

      return login(email, password);
    } on AppException {
      rethrow;
    } catch (e) {
      final error = appExceptionFromError(e);
      logAppException('ApiAuthRepository.register', error);
      throw error;
=======
    try {
      final response = await _dio.post(
        '${ApiConstants.baseUrl}/Auth/register',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return "Kayıt Başarılı";
      } else {
        throw Exception('Kayıt başarısız oldu.');
      }
    } catch (e) {
      throw Exception('Kayıt hatası: $e');
>>>>>>> fa192d73efcf438167cbd826c1dfbd46a3630d43
    }
  }

  @override
  Future<void> logout() async {
<<<<<<< HEAD
    await _tokenStorage.clear();
  }

  @override
  String? getCurrentUserId() => _tokenStorage.userId;

  @override
  String? getCurrentUserEmail() => _tokenStorage.email;

  @override
  String? getCurrentUserRole() => _tokenStorage.role;

  @override
  Future<ForgotPasswordResult> requestPasswordReset(String email) async {
    try {
      final response = await _apiClient.post(
        '/auth/forgot-password',
        {'email': email.trim()},
        auth: false,
      );

      if (response.statusCode != 200) {
        final error = appExceptionFromResponse(response);
        logAppException('ApiAuthRepository.requestPasswordReset', error);
        throw error;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return ForgotPasswordResult(
        message: (data['message'] as String?) ??
            'E-posta kayıtlıysa şifre sıfırlama talimatları gönderildi.',
        resetToken: data['resetToken'] as String?,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      final error = appExceptionFromError(e);
      logAppException('ApiAuthRepository.requestPasswordReset', error);
      throw error;
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await _apiClient.post(
        '/auth/reset-password',
        {
          'email': email.trim(),
          'token': token.trim(),
          'newPassword': newPassword,
        },
        auth: false,
      );

      if (response.statusCode != 200) {
        final error = appExceptionFromResponse(response);
        logAppException('ApiAuthRepository.resetPassword', error);
        throw error;
      }
    } on AppException {
      rethrow;
    } catch (e) {
      final error = appExceptionFromError(e);
      logAppException('ApiAuthRepository.resetPassword', error);
      throw error;
    }
  }
}
=======
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _userIdKey);
    _currentUserId = null;
  }
}
>>>>>>> fa192d73efcf438167cbd826c1dfbd46a3630d43
