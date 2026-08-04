import 'package:expense_tracker/core/network/api_client.dart';
import 'package:expense_tracker/core/storage/token_storage.dart';
import 'package:http/http.dart' as http;

class FakeTokenStorage extends TokenStorage {
  String? _token;
  String? _userId;
  String? _email;

  @override
  Future<void> init() async {}

  @override
  String? get token => _token;

  @override
  String? get userId => _userId;

  @override
  String? get email => _email;

  @override
  Future<void> saveSession({
    required String token,
    required String userId,
    String? email,
  }) async {
    _token = token;
    _userId = userId;
    _email = email;
  }

  @override
  Future<void> clear() async {
    _token = null;
    _userId = null;
    _email = null;
  }
}

class FakeApiClient extends ApiClient {
  FakeApiClient() : super(FakeTokenStorage());

  final List<({String method, String path, Object? body})> requests = [];
  http.Response Function(String method, String path, Object? body)? handler;
  Object? throwOnNext;

  http.Response _respond(String method, String path, Object? body) {
    requests.add((method: method, path: path, body: body));
    if (throwOnNext != null) {
      final error = throwOnNext!;
      throwOnNext = null;
      throw error;
    }
    return handler?.call(method, path, body) ?? http.Response('', 200);
  }

  @override
  Future<http.Response> get(String path, {bool auth = true}) async =>
      _respond('GET', path, null);

  @override
  Future<http.Response> post(String path, Object? body,
          {bool auth = true}) async =>
      _respond('POST', path, body);

  @override
  Future<http.Response> put(String path, Object? body,
          {bool auth = true}) async =>
      _respond('PUT', path, body);

  @override
  Future<http.Response> delete(String path, {bool auth = true}) async =>
      _respond('DELETE', path, null);
}
