import '../../../../l10n/app_localizations.dart';

/// Income vs expense for a ledger entry (matches API `TransactionKind`).
enum TransactionKind {
  expense,
  income;

  String get apiValue => switch (this) {
        TransactionKind.expense => 'Expense',
        TransactionKind.income => 'Income',
      };

  String label(AppLocalizations l10n) => switch (this) {
        TransactionKind.expense => l10n.expense,
        TransactionKind.income => l10n.income,
      };

  /// Fixed Turkish label for filters/search haystacks that must stay locale-stable.
  String get labelTr => switch (this) {
        TransactionKind.expense => 'Gider',
        TransactionKind.income => 'Gelir',
      };

  static TransactionKind fromApi(Object? raw) {
    if (raw is String) {
      final normalized = raw.trim().toLowerCase();
      if (normalized == 'income' || normalized == '1') {
        return TransactionKind.income;
      }
    }
    if (raw is num && raw.toInt() == 1) {
      return TransactionKind.income;
    }
    return TransactionKind.expense;
  }
}
