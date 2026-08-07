import 'package:intl/intl.dart';

/// Supported currencies for expense records.
enum AppCurrency {
  tryLira('TRY', 'Türk Lirası', '₺'),
  usd('USD', 'US Dollar', '\$'),
  eur('EUR', 'Euro', '€'),
  gbp('GBP', 'British Pound', '£');

  const AppCurrency(this.code, this.label, this.symbol);

  final String code;
  final String label;
  final String symbol;

  static AppCurrency? tryParse(String? code) {
    if (code == null || code.trim().isEmpty) return null;
    final normalized = code.trim().toUpperCase();
    for (final c in AppCurrency.values) {
      if (c.code == normalized) return c;
    }
    return null;
  }

  /// Safe parse with migration default (TRY) when missing/unknown.
  static AppCurrency fromCode(
    String? code, {
    AppCurrency fallback = AppCurrency.tryLira,
  }) {
    return tryParse(code) ?? fallback;
  }

  /// Formats with [NumberFormat.currency] (handles negatives / locale).
  String format(double amount, {int fractionDigits = 2, String? locale}) {
    final format = NumberFormat.currency(
      locale: locale ?? 'tr_TR',
      symbol: symbol,
      decimalDigits: fractionDigits,
    );
    return format.format(amount);
  }
}
