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

  /// Locale-style grouping for TR (thousands `.`, decimal `,`) with symbol.
  String format(double amount, {int fractionDigits = 2}) {
    final fixed = amount.toStringAsFixed(fractionDigits);
    final parts = fixed.split('.');
    final whole = parts[0];
    final decimal = parts.length > 1 ? parts[1] : ''.padRight(fractionDigits, '0');
    final buffered = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final fromEnd = whole.length - i;
      buffered.write(whole[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buffered.write('.');
    }
    return '$symbol${buffered.toString()},$decimal';
  }
}
