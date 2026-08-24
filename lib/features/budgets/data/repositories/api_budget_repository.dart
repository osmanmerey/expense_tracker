import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/problem_details.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/i_budget_repository.dart';
import '../models/budget_dto.dart';

class ApiBudgetRepository implements IBudgetRepository {
  final ApiClient _apiClient;

  ApiBudgetRepository(this._apiClient);

  @override
  Future<List<Budget>> getBudgets({
    required int year,
    required int month,
  }) async {
    final response =
        await _apiClient.get('/budgets?year=$year&month=$month');
    if (response.statusCode != 200) {
      final error = appExceptionFromResponse(response);
      logAppException('ApiBudgetRepository.getBudgets', error);
      throw error;
    }

    final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
    return jsonList
        .map((e) =>
            BudgetDto.fromApiJson(Map<String, dynamic>.from(e)).toEntity())
        .toList();
  }

  @override
  Future<Budget> createBudget({
    required String category,
    required double limitAmount,
    required int year,
    required int month,
  }) async {
    final body = {
      'category': category,
      'limitAmount': limitAmount,
      'year': year,
      'month': month,
    };
    final response = await _apiClient.post('/budgets', body);
    if (response.statusCode != 201 && response.statusCode != 200) {
      final error = _mapBudgetWriteError(response);
      logAppException('ApiBudgetRepository.createBudget', error);
      throw error;
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return BudgetDto.fromApiJson(json).toEntity();
  }

  @override
  Future<void> updateBudget({
    required String id,
    required String category,
    required double limitAmount,
    required int year,
    required int month,
  }) async {
    final body = {
      'category': category,
      'limitAmount': limitAmount,
      'year': year,
      'month': month,
    };
    final response = await _apiClient.put('/budgets/$id', body);
    if (response.statusCode != 204 && response.statusCode != 200) {
      final error = _mapBudgetWriteError(response);
      logAppException('ApiBudgetRepository.updateBudget', error);
      throw error;
    }
  }

  @override
  Future<void> deleteBudget(String id) async {
    final response = await _apiClient.delete('/budgets/$id');
    if (response.statusCode != 204 && response.statusCode != 200) {
      final error = appExceptionFromResponse(response);
      logAppException('ApiBudgetRepository.deleteBudget', error);
      throw error;
    }
  }

  /// Safety net until API always returns TR detail (matches API ErrorMessages).
  static const _budgetDuplicateTr =
      'Bu kategori ve ay için zaten bir bütçe var.';

  AppException _mapBudgetWriteError(http.Response response) {
    final error = appExceptionFromResponse(response);
    if (error.statusCode == 409 || error.kind == AppErrorKind.conflict) {
      final detail = error.userMessage.toLowerCase();
      // Prefer known budget-duplicate; keep other conflicts' API detail.
      if (detail.contains('budget') ||
          detail.contains('bütçe') ||
          detail.contains('category and month') ||
          detail.contains('e-posta') ||
          detail.contains('email')) {
        final isEmail = detail.contains('e-posta') || detail.contains('email');
        if (isEmail) return error;
        return AppException(
          kind: AppErrorKind.conflict,
          userMessage: _budgetDuplicateTr,
          statusCode: error.statusCode,
          traceId: error.traceId,
          cause: error.cause,
        );
      }
      return AppException(
        kind: AppErrorKind.conflict,
        userMessage: _budgetDuplicateTr,
        statusCode: error.statusCode,
        traceId: error.traceId,
        cause: error.cause,
      );
    }
    return error;
  }
}
