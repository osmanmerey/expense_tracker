import 'package:expense_tracker/core/currency/app_currency.dart';
import 'package:expense_tracker/core/errors/app_exception.dart';
import 'package:expense_tracker/features/auth/domain/models/forgot_password_result.dart';
import 'package:expense_tracker/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_load_result.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/i_expense_repository.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeAuthRepo implements IAuthRepository {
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

class _FakeExpenseRepo implements IExpenseRepository {
  ExpenseLoadResult? nextResult;
  Object? nextThrow;

  @override
  Future<ExpenseLoadResult> getExpenses(String userId) async {
    if (nextThrow != null) throw nextThrow!;
    return nextResult ?? const ExpenseLoadResult(expenses: []);
  }

  @override
  Future<void> addExpense(Expense expense) async {}

  @override
  Future<void> updateExpense(Expense expense) async {}

  @override
  Future<void> deleteExpense(String id) async {}
}

void main() {
  late _FakeExpenseRepo expenses;
  late ExpenseController controller;

  setUp(() {
    Get.testMode = true;
    expenses = _FakeExpenseRepo();
    controller = ExpenseController(expenses, _FakeAuthRepo());
  });

  tearDown(() {
    Get.reset();
  });

  test('API failure with cache sets stale state and keeps list', () async {
    expenses.nextResult = ExpenseLoadResult(
      expenses: [
        Expense(
          id: '1',
          userId: 'u1',
          amount: 10,
          currency: AppCurrency.tryLira,
          category: 'Food',
          date: DateTime(2026, 1, 1),
          description: 'Cached',
        ),
      ],
      isStale: true,
      error: const AppException(
        kind: AppErrorKind.noConnection,
        userMessage:
            'Bağlantı kurulamadı. İnternetinizi kontrol edip tekrar deneyin.',
      ),
    );

    await controller.loadExpenses();

    expect(controller.viewState.value, ViewState.stale);
    expect(controller.expenses, hasLength(1));
    expect(controller.errorMessage.value, contains('Bağlantı'));
  });

  test('timeout without cache sets error state', () async {
    expenses.nextThrow = const AppException(
      kind: AppErrorKind.timeout,
      userMessage:
          'İstek zaman aşımına uğradı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
    );

    await controller.loadExpenses();

    expect(controller.viewState.value, ViewState.error);
    expect(controller.errorMessage.value, contains('zaman aşımı'));
  });

  test('server error without cache sets error state', () async {
    expenses.nextThrow = const AppException(
      kind: AppErrorKind.serverError,
      userMessage: 'Sunucu şu an yanıt veremiyor. Lütfen tekrar deneyin.',
      statusCode: 500,
      traceId: 't-500',
    );

    await controller.loadExpenses();

    expect(controller.viewState.value, ViewState.error);
    expect(controller.errorMessage.value, contains('Sunucu'));
  });
}
