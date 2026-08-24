import '../entities/expense.dart';
import 'expense_load_result.dart';

abstract class IExpenseRepository {
  Future<ExpenseLoadResult> getExpenses(String userId);

  Future<void> addExpense(Expense expense);

  Future<void> updateExpense(Expense expense);

  Future<void> deleteExpense(String id);
}
