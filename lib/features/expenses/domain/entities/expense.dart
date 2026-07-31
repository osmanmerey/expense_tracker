import '../../../../core/currency/app_currency.dart';

class Expense {
  final String id;
  final String userId;
  final double amount;
  final AppCurrency currency;
  final String category;
  final DateTime date;
  final String description;

  Expense({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    required this.description,
  });

  Expense copyWith({
    String? id,
    String? userId,
    double? amount,
    AppCurrency? currency,
    String? category,
    DateTime? date,
    String? description,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }
}
