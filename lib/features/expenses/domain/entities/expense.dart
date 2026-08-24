<<<<<<< HEAD
import '../../../../core/currency/app_currency.dart';
import 'transaction_kind.dart';

=======
>>>>>>> fa192d73efcf438167cbd826c1dfbd46a3630d43
class Expense {
  final String id;
  final String userId;
  final double amount;
  final AppCurrency currency;
  final String category;
  final DateTime date;
  final String description;
  final TransactionKind kind;

  Expense({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    required this.description,
    this.kind = TransactionKind.expense,
  });

<<<<<<< HEAD
  Expense copyWith({
    String? id,
    String? userId,
    double? amount,
    AppCurrency? currency,
    String? category,
    DateTime? date,
    String? description,
    TransactionKind? kind,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
      kind: kind ?? this.kind,
    );
  }
}
=======
  // API'den gelen JSON'ı Dart objesine çevirir
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      description: json['description'] ?? '',
    );
  }

  // Dart objesini API'ye göndermek için JSON'a çevirir
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
    };
  }
}
>>>>>>> fa192d73efcf438167cbd826c1dfbd46a3630d43
