import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/forgot_password_result.dart';
import '../../domain/repositories/i_auth_repository.dart';

class FirebaseAuthRepository implements IAuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Future<String> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return cred.user!.uid;
  }

  @override
  Future<String> register(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    return cred.user!.uid;
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  @override
  String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }

  @override
  Future<ForgotPasswordResult> requestPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
    return const ForgotPasswordResult(
      message: 'E-posta kayıtlıysa şifre sıfırlama talimatları gönderildi.',
    );
  }
  @override
  String? getCurrentUserRole() => null; // Firebase tarafında henüz rol tutmadığımız için şimdilik null dönüyoruz

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    await _auth.confirmPasswordReset(code: token, newPassword: newPassword);
  }
}