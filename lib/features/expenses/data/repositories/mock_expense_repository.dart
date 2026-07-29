import 'dart:math';

import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_load_result.dart';
import '../../domain/repositories/i_expense_repository.dart';

class MockExpenseRepository implements IExpenseRepository {
  final List<Expense> _mockDatabase = [];
  final _random = Random();

  @override
  Future<ExpenseLoadResult> getExpenses(String userId) async {
    await Future.delayed(const Duration(seconds: 2));

    if (_random.nextDouble() < 0.2) {
      throw Exception('Network error occurred while fetching expenses.');
    }

    return ExpenseLoadResult(
      expenses: _mockDatabase.where((e) => e.userId == userId).toList(),
    );
  }

  @override
  Future<void> addExpense(Expense expense) async {
    await Future.delayed(const Duration(seconds: 1));
    _mockDatabase.add(expense);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _mockDatabase.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _mockDatabase[index] = expense;
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _mockDatabase.removeWhere((e) => e.id == id);
  }
}
