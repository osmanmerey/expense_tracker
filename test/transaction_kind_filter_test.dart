import 'package:expense_tracker/core/currency/app_currency.dart';
import 'package:expense_tracker/features/auth/domain/models/forgot_password_result.dart';
import 'package:expense_tracker/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:expense_tracker/features/expenses/domain/entities/transaction_kind.dart';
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
            currency: AppCurrency.tryLira,
            category: 'Yemek',
            date: DateTime(2026, 1, 10),
            description: 'Kahve',
            kind: TransactionKind.expense,
          ),
          Expense(
            id: '2',
            userId: 'u1',
            amount: 1000,
            currency: AppCurrency.tryLira,
            category: 'Maaş',
            date: DateTime(2026, 1, 1),
            description: 'Ocak',
            kind: TransactionKind.income,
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

  test('kind filter and net totals', () async {
    await controller.loadExpenses();

    expect(controller.totalInTry, 10);
    expect(controller.incomeTotalInTry, 1000);
    expect(controller.netTotalInTry, 990);

    controller.setKindFilter(TransactionKind.income);
    expect(controller.visibleExpenses.map((e) => e.id), ['2']);

    controller.setKindFilter(TransactionKind.expense);
    expect(controller.visibleExpenses.map((e) => e.id), ['1']);
    expect(controller.visibleExpenseOnly, hasLength(1));
  });
}
