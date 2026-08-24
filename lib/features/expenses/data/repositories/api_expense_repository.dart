import 'dart:convert';

import 'package:hive/hive.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/problem_details.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_load_result.dart';
import '../../domain/repositories/i_expense_repository.dart';
import '../models/expense_dto.dart';

class ApiExpenseRepository implements IExpenseRepository {
  final ApiClient _apiClient;
  final String _boxName = 'expensesCacheBox';

  ApiExpenseRepository(this._apiClient);

  @override
  Future<ExpenseLoadResult> getExpenses(String userId) async {
    final box = await Hive.openBox(_boxName);
    final cacheKey = 'cached_expenses_$userId';

    try {
      final response = await _apiClient.get('/expenses');
      if (response.statusCode != 200) {
        throw appExceptionFromResponse(response);
      }

      final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
      final expenses = jsonList.map((json) {
        final dto =
            ExpenseDto.fromApiJson(Map<String, dynamic>.from(json), userId);
        return dto.toEntity();
      }).toList();

      final cacheData = expenses.map((e) {
        final dto = ExpenseDto.fromEntity(e);
        final map = dto.toMap();
        map['id'] = dto.id;
        return map;
      }).toList();

      await box.put(cacheKey, cacheData);

      return ExpenseLoadResult(expenses: expenses);
    } catch (e) {
      final appError = e is AppException ? e : appExceptionFromError(e);
      logAppException('ApiExpenseRepository.getExpenses', appError);

      // Expired/invalid session must not be masked by stale cache.
      if (appError.kind == AppErrorKind.unauthorized) {
        throw appError;
      }

      final cachedData = box.get(cacheKey);
      if (cachedData != null) {
        final List<dynamic> rawList = cachedData;
        final cached = rawList.map((data) {
          final dto = ExpenseDto.fromMap(
            data['id'],
            Map<String, dynamic>.from(data),
          );
          return dto.toEntity();
        }).toList();

        return ExpenseLoadResult(
          expenses: cached,
          isStale: true,
          error: appError,
        );
      }

      throw appError;
    }
  }

  @override
  Future<void> addExpense(Expense expense) async {
    final dto = ExpenseDto.fromEntity(expense);
    final response = await _apiClient.post('/expenses', dto.toApiJson());
    if (response.statusCode != 201 && response.statusCode != 200) {
      final error = appExceptionFromResponse(response);
      logAppException('ApiExpenseRepository.addExpense', error);
      throw error;
    }
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final dto = ExpenseDto.fromEntity(expense);
    final response =
        await _apiClient.put('/expenses/${dto.id}', dto.toApiJson());
    if (response.statusCode != 204 && response.statusCode != 200) {
      final error = appExceptionFromResponse(response);
      logAppException('ApiExpenseRepository.updateExpense', error);
      throw error;
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    final response = await _apiClient.delete('/expenses/$id');
    if (response.statusCode != 204 && response.statusCode != 200) {
      final error = appExceptionFromResponse(response);
      logAppException('ApiExpenseRepository.deleteExpense', error);
      throw error;
    }
  }
}
