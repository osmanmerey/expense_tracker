import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../auth/session_guard.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';
import '../storage/token_storage.dart';
import 'problem_details.dart';

/// Thin HTTP wrapper that attaches the JWT as `Authorization: Bearer <token>`
/// on authenticated requests. The token is read from [TokenStorage] and is
/// never logged.
class ApiClient {
  final TokenStorage _tokenStorage;
  final http.Client _client;

  ApiClient(this._tokenStorage, {http.Client? client})
      : _client = client ?? http.Client();

  Uri _uri(String path) => Uri.parse('${ApiConstants.baseUrl}$path');

  Map<String, String> _headers({required bool auth}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = _tokenStorage.token;
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<http.Response> get(String path, {bool auth = true}) =>
      _send('GET', path, auth: auth);

  Future<http.Response> post(String path, Object? body, {bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  Future<http.Response> put(String path, Object? body, {bool auth = true}) =>
      _send('PUT', path, body: body, auth: auth);

  Future<http.Response> delete(String path, {bool auth = true}) =>
      _send('DELETE', path, auth: auth);

  Future<http.Response> _send(
    String method,
    String path, {
    Object? body,
    required bool auth,
  }) async {
    try {
      final uri = _uri(path);
      final headers = _headers(auth: auth);
      final encoded = body == null ? null : jsonEncode(body);

      late final http.Response response;
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(ApiConstants.requestTimeout);
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: encoded)
              .timeout(ApiConstants.requestTimeout);
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: encoded)
              .timeout(ApiConstants.requestTimeout);
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(ApiConstants.requestTimeout);
        default:
          throw AppException(
            kind: AppErrorKind.unknown,
            userMessage: 'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
          );
      }

      if (auth && response.statusCode == 401) {
        _notifySessionExpired();
      }

      return response;
    } on AppException {
      rethrow;
    } catch (e) {
      final mapped = appExceptionFromError(e);
      _log(method, path, mapped);
      throw mapped;
    }
  }

  void _notifySessionExpired() {
    if (!Get.isRegistered<SessionGuard>()) return;
    // ignore: unawaited_futures
    Get.find<SessionGuard>().onUnauthorized();
  }

  void _log(String method, String path, AppException error) {
    // Never log token, password, or request body — only diagnostics.
    debugPrint(
      '[ApiClient] $method $path -> ${error.kind} status=${error.statusCode} '
      'traceId=${error.traceId}${_causeSuffix(error)}',
    );
  }
}

void logAppException(String context, AppException error) {
  debugPrint(
    '[$context] ${error.kind} status=${error.statusCode} '
    'traceId=${error.traceId} message=${error.userMessage}'
    '${_causeSuffix(error)}',
  );
}

String _causeSuffix(AppException error) {
  final cause = error.cause;
  if (cause == null) return '';
  final stack = cause is Error ? cause.stackTrace : null;
  final stackPart = stack == null ? '' : ' stack=$stack';
  return ' cause=$cause$stackPart';
}
