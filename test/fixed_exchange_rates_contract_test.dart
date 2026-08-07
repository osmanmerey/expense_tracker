import 'package:expense_tracker/core/currency/app_currency.dart';
import 'package:expense_tracker/core/currency/fixed_exchange_rates.dart';
import 'package:flutter_test/flutter_test.dart';

/// Contract with API Common/FixedCurrencyRates.cs — update both together.
void main() {
  test('fixed rates match API FixedCurrencyRates.cs', () {
    expect(FixedExchangeRates.ratesToTry[AppCurrency.tryLira], 1);
    expect(FixedExchangeRates.ratesToTry[AppCurrency.usd], 47);
    expect(FixedExchangeRates.ratesToTry[AppCurrency.eur], 54);
    expect(FixedExchangeRates.ratesToTry[AppCurrency.gbp], 63);
  });
}
