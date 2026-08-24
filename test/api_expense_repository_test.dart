import 'dart:convert';
import 'dart:io';

import 'package:expense_tracker/core/currency/app_currency.dart';
import 'package:expense_tracker/core/errors/app_exception.dart';
import 'package:expense_tracker/features/expenses/data/repositories/api_expense_repository.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

import 'helpers/fakes.dart';

void main() {
  late Directory tempDir;
  late FakeApiClient api;
  late ApiExpenseRepository repository;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('hive_test_');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  setUp(() async {
    api = FakeApiClient();
    repository = ApiExpenseRepository(api);
    if (await Hive.boxExists('expensesCacheBox')) {
      await Hive.deleteBoxFromDisk('expensesCacheBox');
    }
  });

  Expense sampleExpense({String id = ''}) => Expense(
        id: id,
        userId: 'user-1',
        amount: 42.5,
        currency: AppCurrency.usd,
        category: 'Food',
        date: DateTime.parse('2026-07-22T10:00:00Z'),
        description: 'Groceries',
      );

  test('getExpenses parses API list and maps title to description', () async {
    api.handler = (method, path, body) => http.Response(
          jsonEncode([
            {
              'id': 'e1',
              'title': 'Groceries',
              'amount': 42.5,
              'date': '2026-07-22T10:00:00Z',
              'category': 'Food',
            }
          ]),
          200,
        );

    final result = await repository.getExpenses('user-1');

    expect(result.expenses, hasLength(1));
    expect(result.isStale, isFalse);
    expect(result.expenses.first.id, 'e1');
    expect(result.expenses.first.description, 'Groceries');
    expect(api.requests.single.path, '/expenses');
  });

  test('getExpenses returns stale cache when API fails', () async {
    api.handler = (method, path, body) => http.Response(
          jsonEncode([
            {
              'id': 'cached-1',
              'title': 'Rent',
              'amount': 100.0,
              'date': '2026-07-01T00:00:00Z',
              'category': 'Housing',
            }
          ]),
          200,
        );
    await repository.getExpenses('user-1');

    api.handler = (method, path, body) => http.Response.bytes(
          utf8.encode(jsonEncode({
            'title': 'Internal Server Error',
            'status': 500,
            'detail': 'Beklenmeyen bir hata olustu.',
            'traceId': 'trace-500',
          })),
          500,
          headers: {'content-type': 'application/problem+json; charset=utf-8'},
        );

    final result = await repository.getExpenses('user-1');

    expect(result.isStale, isTrue);
    expect(result.expenses, hasLength(1));
    expect(result.expenses.first.id, 'cached-1');
    expect(result.error, isA<AppException>());
    expect(result.error!.kind, AppErrorKind.serverError);
  });

  test('getExpenses throws when API fails and no cache exists', () async {
    api.handler = (method, path, body) => http.Response.bytes(
          utf8.encode(jsonEncode({
            'title': 'Service Unavailable',
            'status': 503,
            'detail': 'Servis gecici olarak kullanilamiyor.',
            'traceId': 'trace-503',
          })),
          503,
          headers: {'content-type': 'application/problem+json; charset=utf-8'},
        );

    await expectLater(
      repository.getExpenses('user-without-cache'),
      throwsA(isA<AppException>().having(
        (e) => e.kind,
        'kind',
        AppErrorKind.serverUnavailable,
      )),
    );
  });

  test('getExpenses marks stale on connection failure with cache', () async {
    api.handler = (method, path, body) => http.Response(
          jsonEncode([
            {
              'id': 'cached-2',
              'title': 'Cafe',
              'amount': 12.0,
              'date': '2026-07-01T00:00:00Z',
              'category': 'Food',
            }
          ]),
          200,
        );
    await repository.getExpenses('user-1');

    api.throwOnNext = const SocketException('Connection refused');
    final result = await repository.getExpenses('user-1');

    expect(result.isStale, isTrue);
    expect(result.expenses.first.id, 'cached-2');
    expect(result.error?.kind, AppErrorKind.noConnection);
  });

  test('addExpense POSTs to /expenses with title from description', () async {
    api.handler = (method, path, body) => http.Response('{}', 201);

    await repository.addExpense(sampleExpense());

    final request = api.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/expenses');
    final sent = request.body as Map<String, dynamic>;
    expect(sent['title'], 'Groceries');
    expect(sent['currency'], 'USD');
    expect(sent['amount'], 42.5);
  });

  test('addExpense throws AppException on validation failure', () async {
    api.handler = (method, path, body) => http.Response.bytes(
          utf8.encode(jsonEncode({
            'title': 'One or more validation errors occurred.',
            'status': 400,
            'errors': {
              'Amount': ['The field Amount must be between 0.01 and ...']
            },
            'traceId': 'trace-400',
          })),
          400,
          headers: {'content-type': 'application/problem+json; charset=utf-8'},
        );

    await expectLater(
      repository.addExpense(sampleExpense()),
      throwsA(isA<AppException>().having(
        (e) => e.kind,
        'kind',
        AppErrorKind.validation,
      )),
    );
  });

  test('updateExpense PUTs to /expenses/{id}', () async {
    api.handler = (method, path, body) => http.Response('', 204);

    await repository.updateExpense(sampleExpense(id: 'e9'));

    expect(api.requests.single.method, 'PUT');
    expect(api.requests.single.path, '/expenses/e9');
  });

  test('deleteExpense DELETEs /expenses/{id}', () async {
    api.handler = (method, path, body) => http.Response('', 204);

    await repository.deleteExpense('e5');

    expect(api.requests.single.method, 'DELETE');
    expect(api.requests.single.path, '/expenses/e5');
  });
}
