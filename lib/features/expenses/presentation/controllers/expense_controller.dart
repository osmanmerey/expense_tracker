import 'package:get/get.dart';

import '../../../../core/currency/app_currency.dart';
import '../../../../core/currency/fixed_exchange_rates.dart';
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
  var isSaving = false.obs;

  /// Display-only filter. Never mutates record currency.
  final currencyFilter = Rxn<AppCurrency>();

  @override
  void onInit() {
    super.onInit();
    loadExpenses();
  }

  List<Expense> get visibleExpenses {
    final filter = currencyFilter.value;
    if (filter == null) return expenses.toList();
    return expenses.where((e) => e.currency == filter).toList();
  }

  void setCurrencyFilter(AppCurrency? currency) {
    currencyFilter.value = currency;
  }

  Iterable<({double amount, AppCurrency currency})> get _visibleAmountRows =>
      visibleExpenses.map((e) => (amount: e.amount, currency: e.currency));

  Map<AppCurrency, double> get totalsByCurrency =>
      FixedExchangeRates.totalsByCurrency(_visibleAmountRows);

  double get totalInTry => FixedExchangeRates.totalInTry(_visibleAmountRows);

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
    required AppCurrency currency,
    required String category,
    required DateTime date,
    required String description,
  }) async {
    if (isSaving.value) return;
    try {
      isSaving.value = true;

      final cleanAmountText = amountText.trim().replaceAll(',', '.');
      if (cleanAmountText.isEmpty) {
        throw const AppException(
          kind: AppErrorKind.validation,
          userMessage: 'Lütfen bir tutar girin.',
        );
      }

      final amount = double.tryParse(cleanAmountText);
      if (amount == null) {
        throw const AppException(
          kind: AppErrorKind.validation,
          userMessage: 'Geçerli bir tutar girin.',
        );
      }
      if (amount <= 0) {
        throw const AppException(
          kind: AppErrorKind.validation,
          userMessage: 'Tutar sıfır veya negatif olamaz.',
        );
      }
      if (amount < 0.01) {
        throw const AppException(
          kind: AppErrorKind.validation,
          userMessage: 'Tutar en az 0,01 olmalıdır.',
        );
      }

      if (category.trim().isEmpty) {
        throw const AppException(
          kind: AppErrorKind.validation,
          userMessage: 'Lütfen bir kategori seçin.',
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
        currency: currency,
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
      Get.snackbar(
        'Kaydedildi',
        'Harcama başarıyla kaydedildi.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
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
    } finally {
      isSaving.value = false;
    }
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
