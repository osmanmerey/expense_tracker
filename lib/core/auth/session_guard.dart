import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../storage/token_storage.dart';
import '../../features/expenses/presentation/controllers/expense_controller.dart';

/// Clears the local session and returns to the auth screen when a protected
/// API call receives HTTP 401 (expired / invalid JWT).
class SessionGuard {
  final TokenStorage _tokenStorage;
  bool _handling = false;

  SessionGuard(this._tokenStorage);

  Future<void> onUnauthorized() async {
    if (_handling) return;
    if (_tokenStorage.token == null || _tokenStorage.token!.isEmpty) return;

    _handling = true;
    try {
      await _tokenStorage.clear();
      if (Get.isRegistered<ExpenseController>()) {
        Get.find<ExpenseController>().expenses.clear();
      }

      final onAuth = Get.currentRoute == AppRoutes.auth ||
          Get.currentRoute == AppRoutes.forgotPassword ||
          Get.currentRoute == AppRoutes.resetPassword;
      if (!onAuth) {
        Get.offAllNamed(AppRoutes.auth);
        // Snackbar needs a mounted overlay (skip in unit tests).
        if (!Get.testMode && Get.overlayContext != null) {
          Get.snackbar(
            'Oturum sona erdi',
            'Güvenliğiniz için çıkış yapıldı. Lütfen tekrar giriş yapın.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 4),
            margin: const EdgeInsets.all(12),
          );
        }
      }
    } finally {
      _handling = false;
    }
  }
}
