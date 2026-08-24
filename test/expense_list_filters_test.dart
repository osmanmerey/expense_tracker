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
            currency: AppCurrency.tryLira,
            category: 'Yemek',
            date: DateTime(2026, 1, 10),
            description: 'Kahve',
          ),
          Expense(
            id: '2',
            userId: 'u1',
            amount: 50,
            currency: AppCurrency.usd,
            category: 'Ulaşım',
            date: DateTime(2026, 2, 1),
            description: 'Taxi',
          ),
          Expense(
            id: '3',
            userId: 'u1',
            amount: 5,
            currency: AppCurrency.tryLira,
            category: 'Market',
            date: DateTime(2026, 1, 20),
            description: 'Süt',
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
    'search filters by category or description without mutating source',
    () async {
      await controller.loadExpenses();
      controller.setSearchQuery('kahve');
      expect(controller.visibleExpenses.map((e) => e.id), ['1']);
      expect(controller.expenses, hasLength(3));

      controller.setSearchQuery('ulaşım');
      expect(controller.visibleExpenses.map((e) => e.id), ['2']);
    },
  );

  test('date range is inclusive by calendar day', () async {
    await controller.loadExpenses();
    controller.setDateRange(
      from: DateTime(2026, 1, 15),
      to: DateTime(2026, 1, 31),
    );
    expect(controller.visibleExpenses.map((e) => e.id), ['3']);
  });

  test('sort by amount uses TRY equivalents', () async {
    await controller.loadExpenses();
    controller.setSortMode(ExpenseSortMode.amountHigh);
    expect(controller.visibleExpenses.map((e) => e.id).toList(), [
      '2',
      '1',
      '3',
    ]);

    controller.setSortMode(ExpenseSortMode.dateOldest);
    expect(controller.visibleExpenses.map((e) => e.id).toList(), [
      '1',
      '3',
      '2',
    ]);
  });

  test('clearListFilters resets search date sort and currency', () async {
    await controller.loadExpenses();
    controller.setCurrencyFilter(AppCurrency.tryLira);
    controller.setSearchQuery('x');
    controller.setDateRange(
      from: DateTime(2026, 1, 1),
      to: DateTime(2026, 1, 2),
    );
    controller.setSortMode(ExpenseSortMode.amountLow);

    controller.clearListFilters();
    expect(controller.currencyFilter.value, isNull);
    expect(controller.kindFilter.value, isNull);
    expect(controller.searchQuery.value, isEmpty);
    expect(controller.dateFrom.value, isNull);
    expect(controller.dateTo.value, isNull);
    expect(controller.sortMode.value, ExpenseSortMode.dateNewest);
    expect(controller.visibleExpenses, hasLength(3));
  });
}
