import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../expenses/presentation/controllers/expense_controller.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../domain/repositories/i_auth_repository.dart';

class AuthController extends GetxController {
  final IAuthRepository _authRepository;

  AuthController(this._authRepository);

  var isLoading = false.obs;
  var errorMessage = ''.obs;

  Future<void> submitAuthForm({
    required String email,
    required String password,
    required bool isLogin,
  }) async {
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();

    if (cleanEmail.isEmpty || cleanPassword.isEmpty) {
      Get.snackbar('Uyarı', 'Lütfen tüm alanları doldurun.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    bool success;
    if (isLogin) {
      success = await login(cleanEmail, cleanPassword);
    } else {
      success = await register(cleanEmail, cleanPassword);
    }

    if (success) {
      Get.find<ExpenseController>().loadExpenses();
      Get.offAll(() => const ExpensesPage());
    } else {
      Get.snackbar(
        'Hata',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _authRepository.login(email, password);
      return true;
    } catch (e) {
      final error = e is AppException
          ? e
          : const AppException(
              kind: AppErrorKind.unknown,
              userMessage: 'Giriş başarısız. Lütfen tekrar deneyin.',
            );
      logAppException('AuthController.login', error);
      errorMessage.value = error.userMessage;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _authRepository.register(email, password);
      return true;
    } catch (e) {
      final error = e is AppException
          ? e
          : const AppException(
              kind: AppErrorKind.unknown,
              userMessage: 'Kayıt başarısız. Lütfen tekrar deneyin.',
            );
      logAppException('AuthController.register', error);
      errorMessage.value = error.userMessage;
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
