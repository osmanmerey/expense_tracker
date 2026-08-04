import '../entities/budget.dart';

abstract class IBudgetRepository {
  Future<List<Budget>> getBudgets({required int year, required int month});

  Future<Budget> createBudget({
    required String category,
    required double limitAmount,
    required int year,
    required int month,
  });

  Future<void> updateBudget({
    required String id,
    required String category,
    required double limitAmount,
    required int year,
    required int month,
  });

  Future<void> deleteBudget(String id);
}
