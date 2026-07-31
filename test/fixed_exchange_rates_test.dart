import 'package:expense_tracker/core/currency/app_currency.dart';
import 'package:expense_tracker/core/currency/fixed_exchange_rates.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/category_pie_chart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FixedExchangeRates', () {
    test('converts fixed rates correctly', () {
      expect(FixedExchangeRates.convertToTryAmount(10, AppCurrency.tryLira), 10);
      expect(FixedExchangeRates.convertToTryAmount(10, AppCurrency.usd), 470);
      expect(FixedExchangeRates.convertToTryAmount(10, AppCurrency.eur), 540);
      expect(FixedExchangeRates.convertToTryAmount(10, AppCurrency.gbp), 630);
    });

    test('grand total mixes currencies via TRY', () {
      final total = FixedExchangeRates.totalInTry([
        (amount: 10, currency: AppCurrency.tryLira),
        (amount: 10, currency: AppCurrency.usd),
        (amount: 10, currency: AppCurrency.eur),
        (amount: 10, currency: AppCurrency.gbp),
      ]);
      expect(total, 10 + 470 + 540 + 630);
    });

    test('totalsByCurrency does not convert', () {
      final totals = FixedExchangeRates.totalsByCurrency([
        (amount: 5, currency: AppCurrency.usd),
        (amount: 3, currency: AppCurrency.usd),
        (amount: 2, currency: AppCurrency.eur),
      ]);
      expect(totals[AppCurrency.usd], 8);
      expect(totals[AppCurrency.eur], 2);
      expect(totals[AppCurrency.tryLira], 0);
    });

    test('does not mutate original record values', () {
      final expense = Expense(
        id: '1',
        userId: 'u',
        amount: 10,
        currency: AppCurrency.usd,
        category: 'Food',
        date: DateTime(2026, 1, 1),
        description: 'x',
      );

      FixedExchangeRates.convertToTryAmount(expense.amount, expense.currency);

      expect(expense.amount, 10);
      expect(expense.currency, AppCurrency.usd);
    });
  });

  group('Category chart slices', () {
    test('sizes slices by TRY equivalent not raw amount', () {
      final expenses = [
        Expense(
          id: '1',
          userId: 'u',
          amount: 10,
          currency: AppCurrency.tryLira,
          category: 'A',
          date: DateTime(2026, 1, 1),
          description: '',
        ),
        Expense(
          id: '2',
          userId: 'u',
          amount: 10,
          currency: AppCurrency.usd,
          category: 'B',
          date: DateTime(2026, 1, 1),
          description: '',
        ),
      ];

      final slices = buildCategoryChartSlices(expenses, otherThresholdPct: 0);
      final a = slices.firstWhere((s) => s.category == 'A');
      final b = slices.firstWhere((s) => s.category == 'B');

      expect(a.amountInTry, 10);
      expect(b.amountInTry, 470);
      expect(b.percentage > a.percentage, isTrue);

      final pctSum = slices.fold<double>(0, (s, e) => s + e.percentage);
      expect(pctSum, closeTo(100, 0.2));
    });

    test('empty expenses yield empty slices', () {
      expect(buildCategoryChartSlices(const []), isEmpty);
    });

    test('merges tiny slices into Diğer', () {
      final expenses = [
        Expense(
          id: '1',
          userId: 'u',
          amount: 100,
          currency: AppCurrency.tryLira,
          category: 'Big',
          date: DateTime(2026, 1, 1),
          description: '',
        ),
        Expense(
          id: '2',
          userId: 'u',
          amount: 1,
          currency: AppCurrency.tryLira,
          category: 'Tiny',
          date: DateTime(2026, 1, 1),
          description: '',
        ),
      ];

      final slices = buildCategoryChartSlices(expenses, otherThresholdPct: 3);
      expect(slices.any((s) => s.category == 'Diğer'), isTrue);
      expect(slices.any((s) => s.category == 'Tiny'), isFalse);
    });
  });
}
