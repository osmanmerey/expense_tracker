/// Shared category lists (expense form, budgets, chart colors).
abstract final class ExpenseCategories {
  static const List<String> expense = [
    'Yemek',
    'Ulaşım',
    'Fatura',
    'Market',
    'Diğer',
  ];

  static const List<String> income = [
    'Maaş',
    'Freelance',
    'Yatırım',
    'Hediye',
    'Diğer',
  ];

  /// Fallback title body when description is empty (API title encoding).
  static const String defaultTitleFallback = 'Harcama';
}
