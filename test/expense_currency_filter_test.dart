import 'package:expense_tracker/core/currency/app_currency.dart';
import 'package:expense_tracker/features/auth/domain/models/forgot_password_result.dart';
import 'package:expense_tracker/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_load_result.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/i_expense_repository.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Auth implements IAuthRepository {
  @override
  Future<String> login(String email, String password) async => 'u1';

  @override
  Future<String> register(String email, String password) async => 'u1';

  @override
  Future<void> logout() async {}

  @override
  String? getCurrentUserId() => 'u1';

  @override
  String? getCurrentUserEmail() => 'u1@example.com';

  @override
  String? getCurrentUserRole() => null;

  @override
  Future<ForgotPasswordResult> requestPasswordReset(String email) async =>
      const ForgotPasswordResult(message: 'ok');

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {}
}

class _Repo implements IExpenseRepository {
  @override
  Future<ExpenseLoadResult> getExpenses(String userId) async =>
      ExpenseLoadResult(
        expenses: [
          Expense(
            id: '1',
            userId: 'u1',
            amount: 10,
            currency: AppCurrency.usd,
            category: 'A',
            date: DateTime(2026, 1, 1),
            description: 'usd',
          ),
          Expense(
            id: '2',
            userId: 'u1',
            amount: 20,
            currency: AppCurrency.eur,
            category: 'B',
            date: DateTime(2026, 1, 1),
            description: 'eur',
          ),
        ],
      );

  @override
  Future<void> addExpense(Expense expense) async {}

  @override
  Future<void> updateExpense(Expense expense) async {}

  @override
  Future<void> deleteExpense(String id) async {}
}

void main() {
  late ExpenseController controller;

  setUp(() {
    Get.testMode = true;
    controller = ExpenseController(_Repo(), _Auth());
  });

  tearDown(Get.reset);

  test(
    'currency filter changes visibility only, not record currency',
    () async {
      await controller.loadExpenses();

      expect(
        controller.expenses.every(
          (e) => e.currency == AppCurrency.usd || e.currency == AppCurrency.eur,
        ),
        isTrue,
      );

      controller.setCurrencyFilter(AppCurrency.usd);
      expect(controller.visibleExpenses, hasLength(1));
      expect(controller.visibleExpenses.first.currency, AppCurrency.usd);
      expect(
        controller.expenses.firstWhere((e) => e.id == '2').currency,
        AppCurrency.eur,
      );

      controller.setCurrencyFilter(null);
      expect(controller.visibleExpenses, hasLength(2));
      expect(
        controller.expenses.firstWhere((e) => e.id == '1').currency,
        AppCurrency.usd,
      );
    },
  );

  test('totalInTry uses fixed rates on visible set', () async {
    await controller.loadExpenses();
    expect(controller.totalInTry, 10 * 47 + 20 * 54);

    controller.setCurrencyFilter(AppCurrency.usd);
    expect(controller.totalInTry, 470);
  });
}
