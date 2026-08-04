import 'dart:convert';

import 'package:expense_tracker/features/budgets/data/repositories/api_budget_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'helpers/fakes.dart';

void main() {
  late FakeApiClient api;
  late ApiBudgetRepository repository;

  setUp(() {
    api = FakeApiClient();
    repository = ApiBudgetRepository(api);
  });

  test('getBudgets maps spent and over-budget flags', () async {
    api.handler = (method, path, body) => http.Response(
          jsonEncode([
            {
              'id': 'b1',
              'category': '',
              'limitAmount': 500,
              'year': 2026,
              'month': 7,
              'spentAmount': 120,
              'remainingAmount': 380,
              'isOverBudget': false,
            }
          ]),
          200,
        );

    final list = await repository.getBudgets(year: 2026, month: 7);

    expect(list, hasLength(1));
    expect(list.first.isOverall, isTrue);
    expect(list.first.spentAmount, 120);
    expect(list.first.isOverBudget, isFalse);
    expect(api.requests.single.path, '/budgets?year=2026&month=7');
  });

  test('createBudget posts body and returns entity', () async {
    api.handler = (method, path, body) => http.Response(
          jsonEncode({
            'id': 'b2',
            'category': 'Yemek',
            'limitAmount': 200,
            'year': 2026,
            'month': 7,
            'spentAmount': 0,
            'remainingAmount': 200,
            'isOverBudget': false,
          }),
          201,
        );

    final created = await repository.createBudget(
      category: 'Yemek',
      limitAmount: 200,
      year: 2026,
      month: 7,
    );

    expect(created.id, 'b2');
    expect(created.category, 'Yemek');
    expect(api.requests.single.method, 'POST');
  });
}
