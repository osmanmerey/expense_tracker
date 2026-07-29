import 'dart:convert';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/problem_details.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/repositories/i_auth_repository.dart';

class ApiAuthRepository implements IAuthRepository {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  ApiAuthRepository(this._apiClient, this._tokenStorage);

  @override
  Future<String> login(String email, String password) async {
    try {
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

      await _tokenStorage.saveSession(token: token, userId: userId);
      return userId;
    } on AppException {
      rethrow;
    } catch (e) {
      final error = appExceptionFromError(e);
      logAppException('ApiAuthRepository.login', error);
      throw error;
    }
  }

  @override
  Future<String> register(String email, String password) async {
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
    }
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clear();
  }

  @override
  String? getCurrentUserId() => _tokenStorage.userId;
}
