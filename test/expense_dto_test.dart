import 'package:expense_tracker/core/currency/app_currency.dart';
import 'package:expense_tracker/features/expenses/data/models/expense_dto.dart';
import 'package:expense_tracker/features/expenses/domain/entities/transaction_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpenseDto API mapping', () {
    test('fromApiJson migrates legacy title without currency to TRY', () {
      final json = {
        'id': 'abc-123',
        'title': 'Lunch',
        'amount': 25.5,
        'date': '2026-07-22T10:00:00Z',
        'category': 'Food',
      };

      final dto = ExpenseDto.fromApiJson(json, 'user-1');

      expect(dto.id, 'abc-123');
      expect(dto.userId, 'user-1');
      expect(dto.description, 'Lunch');
      expect(dto.amount, 25.5);
      expect(dto.currency, AppCurrency.tryLira);
      expect(dto.category, 'Food');
      expect(dto.kind, TransactionKind.expense);
    });

    test('fromApiJson parses income kind', () {
      final dto = ExpenseDto.fromApiJson({
        'id': '1',
        'title': '[TRY] Maaş',
        'amount': 1000,
        'date': '2026-01-01T00:00:00Z',
        'category': 'Maaş',
        'kind': 'Income',
      }, 'u');

      expect(dto.kind, TransactionKind.income);
      expect(dto.toApiJson()['kind'], 'Income');
    });

    test('fromApiJson decodes currency prefix from title', () {
      final dto = ExpenseDto.fromApiJson({
        'id': '1',
        'title': '[USD] Coffee',
        'amount': 10,
        'date': '2026-01-01T00:00:00Z',
        'category': 'Food',
      }, 'u');

      expect(dto.currency, AppCurrency.usd);
      expect(dto.description, 'Coffee');
      expect(dto.amount, 10.0);
    });

    test('fromApiJson prefers explicit currency field when present', () {
      final dto = ExpenseDto.fromApiJson({
        'id': '1',
        'title': 'Plain title',
        'currency': 'EUR',
        'amount': 10,
        'date': '2026-01-01T00:00:00Z',
        'category': 'c',
      }, 'u');

      expect(dto.currency, AppCurrency.eur);
      expect(dto.description, 'Plain title');
    });

    test('unknown currency prefix migrates safely to TRY without crashing', () {
      final decoded = ExpenseDto.decodeTitle('[XYZ] Odd');
      expect(decoded.currency, AppCurrency.tryLira);
      expect(decoded.migrated, isTrue);
    });

    test('toApiJson sends plain title and currency field', () {
      final dto = ExpenseDto(
        id: 'id-1',
        userId: 'user-1',
        amount: 12.0,
        currency: AppCurrency.gbp,
        category: 'Bills',
        dateMilliseconds:
            DateTime.parse('2026-03-05T08:30:00Z').millisecondsSinceEpoch,
        description: 'Electricity',
      );

      final json = dto.toApiJson();

      expect(json['title'], 'Electricity');
      expect(json['currency'], 'GBP');
      expect(json['amount'], 12.0);
      expect(json['category'], 'Bills');
      expect(json['kind'], 'Expense');
      expect(json.containsKey('userId'), isFalse);
    });

    test('plainTitle escapes user-typed [EUR] so it is not a currency code', () {
      final title = ExpenseDto.plainTitle(
        description: '[EUR] kira',
        category: 'Fatura',
      );
      expect(title.startsWith('［EUR］'), isTrue);

      final encodedLegacy = ExpenseDto.encodeTitle(
        description: '[EUR] kira',
        currency: AppCurrency.tryLira,
        category: 'Fatura',
      );
      final decoded = ExpenseDto.decodeTitle(encodedLegacy);
      expect(decoded.currency, AppCurrency.tryLira);
      expect(decoded.description, '[EUR] kira');
    });

    test('round-trips through entity preserving currency', () {
      final dto = ExpenseDto.fromApiJson({
        'id': 'r1',
        'title': '[EUR] Coffee',
        'amount': 4.25,
        'date': '2026-07-22T10:00:00Z',
        'category': 'Food',
      }, 'user-9');

      final entity = dto.toEntity();
      final back = ExpenseDto.fromEntity(entity);

      expect(back.description, 'Coffee');
      expect(back.currency, AppCurrency.eur);
      expect(back.userId, 'user-9');
      expect(back.amount, 4.25);
    });

    test('fromMap migrates legacy cache without currency to TRY', () {
      final dto = ExpenseDto.fromMap('x', {
        'userId': 'u',
        'amount': 5,
        'category': 'Food',
        'date': 0,
        'description': 'Old',
      });

      expect(dto.currency, AppCurrency.tryLira);
      expect(dto.description, 'Old');
    });

    test('toMap persists currency code', () {
      final dto = ExpenseDto(
        id: '1',
        userId: 'u',
        amount: 1,
        currency: AppCurrency.usd,
        category: 'c',
        dateMilliseconds: 0,
        description: 'd',
      );

      expect(dto.toMap()['currency'], 'USD');
    });
  });
}
