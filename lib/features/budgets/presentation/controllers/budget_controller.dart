import 'package:get/get.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/notifications/budget_alert_coordinator.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/i_budget_repository.dart';

enum BudgetViewState { loading, empty, error, success }

class BudgetController extends GetxController {
  final IBudgetRepository _repository;

  BudgetController(this._repository);

  var viewState = BudgetViewState.loading.obs;
  var budgets = <Budget>[].obs;
  var errorMessage = ''.obs;
  var isSaving = false.obs;

  final year = DateTime.now().year.obs;
  final month = DateTime.now().month.obs;

  @override
  void onInit() {
    super.onInit();
    loadBudgets();
  }

  Future<void> loadBudgets() async {
    try {
      viewState.value = BudgetViewState.loading;
      final list = await _repository.getBudgets(
        year: year.value,
        month: month.value,
      );
      budgets.value = list;
      viewState.value =
          list.isEmpty ? BudgetViewState.empty : BudgetViewState.success;
      // ignore: unawaited_futures
      BudgetAlertCoordinator.tryFind()?.notifyForOverBudgets(list);
    } catch (e) {
      final error = e is AppException
          ? e
          : AppException(
              kind: AppErrorKind.unknown,
              userMessage: 'Bütçeler yüklenemedi. Lütfen tekrar deneyin.',
              cause: e,
            );
      logAppException('BudgetController.loadBudgets', error);
      errorMessage.value = error.userMessage;
      viewState.value = BudgetViewState.error;
    }
  }

  void shiftMonth(int delta) {
    var y = year.value;
    var m = month.value + delta;
    while (m < 1) {
      m += 12;
      y -= 1;
    }
    while (m > 12) {
      m -= 12;
      y += 1;
    }
    year.value = y;
    month.value = m;
    loadBudgets();
  }

  Future<bool> saveBudget({
    String? existingId,
    required String category,
    required String amountText,
  }) async {
    if (isSaving.value) return false;
    try {
      isSaving.value = true;
      final clean = amountText.trim().replaceAll(',', '.');
      final amount = double.tryParse(clean);
      if (amount == null || amount < 0.01) {
        throw const AppException(
          kind: AppErrorKind.validation,
          userMessage: 'Geçerli bir limit tutarı girin (en az 0,01).',
        );
      }

      if (existingId == null || existingId.isEmpty) {
        await _repository.createBudget(
          category: category.trim(),
          limitAmount: amount,
          year: year.value,
          month: month.value,
        );
      } else {
        await _repository.updateBudget(
          id: existingId,
          category: category.trim(),
          limitAmount: amount,
          year: year.value,
          month: month.value,
        );
      }

      await loadBudgets();
      Get.snackbar(
        'Kaydedildi',
        'Bütçe güncellendi.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      return true;
    } catch (e) {
      final error = e is AppException
          ? e
          : const AppException(
              kind: AppErrorKind.unknown,
              userMessage: 'Bütçe kaydedilemedi.',
            );
      logAppException('BudgetController.saveBudget', error);
      Get.snackbar('Hata', error.userMessage,
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _repository.deleteBudget(id);
      await loadBudgets();
      Get.snackbar(
        'Silindi',
        'Bütçe kaldırıldı.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      final error = e is AppException
          ? e
          : const AppException(
              kind: AppErrorKind.unknown,
              userMessage: 'Bütçe silinemedi.',
            );
      logAppException('BudgetController.deleteBudget', error);
      Get.snackbar('Hata', error.userMessage,
          snackPosition: SnackPosition.BOTTOM);
    }
  }
}
