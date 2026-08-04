import '../models/forgot_password_result.dart';

abstract class IAuthRepository {
  Future<String> login(String email, String password);
  Future<String> register(String email, String password);
  Future<void> logout();
  String? getCurrentUserId();

  /// Display email for the signed-in user, if known.
  String? getCurrentUserEmail();

  Future<ForgotPasswordResult> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  });
}
