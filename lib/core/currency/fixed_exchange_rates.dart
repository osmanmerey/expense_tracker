import 'app_currency.dart';

/// Central fixed FX rates expressed as **1 unit of currency = N TRY**.
///
/// Offline/default copy of API `GET /api/currencies` (`FixedCurrencyRates.cs`:
/// USD=47, EUR=54, GBP=63). Prefer the API endpoint when online; keep this
/// map in sync for offline totals / tests.
///
/// Used only for totals, comparisons, and chart slice sizes.
/// Never overwrite a record's original amount/currency with converted values.
abstract final class FixedExchangeRates {
  static const Map<AppCurrency, double> ratesToTry = {
    AppCurrency.tryLira: 1,
    AppCurrency.usd: 47,
    AppCurrency.eur: 54,
    AppCurrency.gbp: 63,
  };

  static const String disclosure =
      'Grafik ve toplam hesaplamalarında sabit döviz kurları kullanılmaktadır.';

  /// Shown once on the totals card — chart should not repeat this label.
  static const String totalLabel = 'Sabit kur üzerinden TL karşılığı';

  /// Converts [amount] in [currency] to TRY using fixed rates.
  /// Unknown currencies fall back safely to treating amount as TRY (rate 1)
  /// after logging via returned [ConversionResult].
  static ConversionResult convertToTry(double amount, AppCurrency currency) {
    final rate = ratesToTry[currency];
    if (rate == null) {
      return ConversionResult(
        amountInTry: _roundTry(amount),
        usedFallback: true,
      );
    }
    return ConversionResult(
      amountInTry: _roundTry(amount * rate),
      usedFallback: false,
    );
  }

  static double convertToTryAmount(double amount, AppCurrency currency) {
    return convertToTry(amount, currency).amountInTry;
  }

  static double _roundTry(double value) =>
      (value * 100).roundToDouble() / 100;

  /// Sum of original amounts grouped by currency (no conversion).
  static Map<AppCurrency, double> totalsByCurrency(
    Iterable<({double amount, AppCurrency currency})> records,
  ) {
    final totals = <AppCurrency, double>{
      for (final c in AppCurrency.values) c: 0,
    };
    for (final r in records) {
      totals[r.currency] = _roundTry((totals[r.currency] ?? 0) + r.amount);
    }
    return totals;
  }

  /// Grand total in TRY via fixed rates.
  static double totalInTry(
    Iterable<({double amount, AppCurrency currency})> records,
  ) {
    var sum = 0.0;
    for (final r in records) {
      sum += convertToTryAmount(r.amount, r.currency);
    }
    return _roundTry(sum);
  }

  /// Category totals in TRY for chart slices.
  static Map<String, double> categoryTotalsInTry(
    Iterable<({double amount, AppCurrency currency, String category})> records,
  ) {
    final totals = <String, double>{};
    for (final r in records) {
      final tryAmount = convertToTryAmount(r.amount, r.currency);
      totals.update(
        r.category,
        (v) => _roundTry(v + tryAmount),
        ifAbsent: () => tryAmount,
      );
    }
    return totals;
  }
}

class ConversionResult {
  final double amountInTry;
  final bool usedFallback;

  const ConversionResult({
    required this.amountInTry,
    required this.usedFallback,
  });
}
