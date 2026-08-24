import 'package:expense_tracker/core/auth/session_guard.dart';
import 'package:expense_tracker/core/routes/app_routes.dart';
import 'package:expense_tracker/core/storage/token_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStorage storage;
  late SessionGuard guard;

  setUp(() async {
    Get.testMode = true;
    FlutterSecureStorage.setMockInitialValues({});
    storage = TokenStorage();
    await storage.init();
    await storage.saveSession(
      token: 'expired-token',
      userId: 'u1',
      email: 'u1@example.com',
    );
    guard = SessionGuard(storage);
    Get.put(guard);
  });

  tearDown(() {
    Get.reset();
  });

  test('onUnauthorized clears session', () async {
    expect(storage.token, isNotNull);
    await guard.onUnauthorized();
    expect(storage.token, isNull);
    expect(storage.userId, isNull);
  });

  test('onUnauthorized is a no-op when already logged out', () async {
    await storage.clear();
    await guard.onUnauthorized();
    expect(storage.token, isNull);
  });

  test('route constants for auth screens stay stable', () {
    expect(AppRoutes.auth, '/auth');
    expect(AppRoutes.forgotPassword, contains('forgot'));
  });
}
