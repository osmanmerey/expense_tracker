import '../entities/expense.dart';
import '../../../../core/errors/app_exception.dart';

class ExpenseLoadResult {
  final List<Expense> expenses;

  /// True when data comes from local cache after a failed network/API call.
  final bool isStale;

  final AppException? error;

  const ExpenseLoadResult({
    required this.expenses,
    this.isStale = false,
    this.error,
  });
}
