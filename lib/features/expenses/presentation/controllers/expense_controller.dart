import 'package:get/get.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/domain/repositories/i_auth_repository.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/i_expense_repository.dart';

enum ViewState { loading, empty, error, success, stale }

class ExpenseController extends GetxController {
  final IExpenseRepository _expenseRepository;
  final IAuthRepository _authRepository;

  ExpenseController(this._expenseRepository, this._authRepository);

  var viewState = ViewState.loading.obs;
  var expenses = <Expense>[].obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    try {
      viewState.value = ViewState.loading;
      final userId = _authRepository.getCurrentUserId();

      if (userId == null) {
        throw const AppException(
          kind: AppErrorKind.unauthorized,
          userMessage: 'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.',
        );
      }

      final result = await _expenseRepository.getExpenses(userId);

      if (result.isStale) {
        expenses.value = result.expenses;
        errorMessage.value = result.error?.userMessage ??
            'Bağlantı yok. Gösterilen veriler güncel olmayabilir.';
        viewState.value = ViewState.stale;
        if (result.error != null) {
          logAppException('ExpenseController.loadExpenses.stale', result.error!);
        }
        return;
      }

      if (result.expenses.isEmpty) {
        expenses.clear();
        viewState.value = ViewState.empty;
      } else {
        expenses.value = result.expenses;
        viewState.value = ViewState.success;
      }
    } catch (e) {
      final error = e is AppException
          ? e
          : AppException(
              kind: AppErrorKind.unknown,
              userMessage: 'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
              cause: e,
            );
      logAppException('ExpenseController.loadExpenses', error);
      errorMessage.value = error.userMessage;
      viewState.value = ViewState.error;
    }
  }

  Future<void> saveExpense({
    String? existingId,
    required String amountText,
    required String category,
    required DateTime date,
    required String description,
  }) async {
    try {
      final cleanAmountText = amountText.replaceAll(',', '.');
      final amount = double.parse(cleanAmountText);
      if (amount < 0.01) {
        throw const AppException(
          kind: AppErrorKind.validation,
          userMessage: 'Tutar en az 0,01 olmalıdır.',
        );
      }

      final userId = _authRepository.getCurrentUserId();
      if (userId == null) {
        throw const AppException(
          kind: AppErrorKind.unauthorized,
          userMessage: 'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.',
        );
      }

      final expense = Expense(
        id: existingId ?? '',
        userId: userId,
        amount: amount,
        category: category,
        date: date,
        description: description,
      );

      if (existingId == null || existingId.isEmpty) {
        await _expenseRepository.addExpense(expense);
      } else {
        await _expenseRepository.updateExpense(expense);
      }

      await loadExpenses();
      Get.back();
      Get.snackbar('Başarılı', 'Harcama kaydedildi.',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      final error = e is AppException
          ? e
          : const AppException(
              kind: AppErrorKind.validation,
              userMessage: 'Lütfen geçerli bir tutar girin.',
            );
      logAppException('ExpenseController.saveExpense', error);
      Get.snackbar('Hata', error.userMessage,
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  double get totalExpense {
    return expenses.fold(0, (sum, item) => sum + item.amount);
  }

  Future<void> deleteExpense(String id) async {
    try {
      await _expenseRepository.deleteExpense(id);
      await loadExpenses();
    } catch (e) {
      final error = e is AppException
          ? e
          : AppException(
              kind: AppErrorKind.unknown,
              userMessage: 'Silme işlemi başarısız. Lütfen tekrar deneyin.',
              cause: e,
            );
      logAppException('ExpenseController.deleteExpense', error);
      Get.snackbar('Hata', error.userMessage,
          snackPosition: SnackPosition.BOTTOM);
      await loadExpenses();
    }
  }
}
