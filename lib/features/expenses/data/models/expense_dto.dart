import '../../../../core/currency/app_currency.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/transaction_kind.dart';

/// Maps domain [Expense] to API / Hive representations.
///
/// API has no native `currency` field. Currency is persisted by prefixing
/// the API `title` as `[USD] description` and also stored in Hive cache maps.
class ExpenseDto {
  static final RegExp _currencyTitlePattern =
      RegExp(r'^\[([A-Za-z]{3})\]\s*(.*)$', dotAll: true);

  final String id;
  final String userId;
  final double amount;
  final AppCurrency currency;
  final String category;
  final int dateMilliseconds;
  final String description;
  final TransactionKind kind;

  ExpenseDto({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.category,
    required this.dateMilliseconds,
    required this.description,
    this.kind = TransactionKind.expense,
  });

  /// Parses title encoding. Missing/unknown currency → TRY (safe migration).
  static ({AppCurrency currency, String description, bool migrated})
      decodeTitle(String title) {
    final match = _currencyTitlePattern.firstMatch(title);
    if (match == null) {
      return (
        currency: AppCurrency.tryLira,
        description: title,
        migrated: true,
      );
    }
    final parsed = AppCurrency.tryParse(match.group(1));
    if (parsed == null) {
      return (
        currency: AppCurrency.tryLira,
        description: title,
        migrated: true,
      );
    }
    return (
      currency: parsed,
      description: match.group(2) ?? '',
      migrated: false,
    );
  }

  static String encodeTitle({
    required String description,
    required AppCurrency currency,
    required String category,
  }) {
    final trimmed = description.trim();
    final body = trimmed.isNotEmpty
        ? trimmed
        : (category.trim().isNotEmpty ? category.trim() : 'Harcama');
    return '[${currency.code}] $body';
  }

  factory ExpenseDto.fromMap(String documentId, Map<String, dynamic> map) {
    final kind = TransactionKind.fromApi(map['kind']);
    final rawCurrency = map['currency'] as String?;
    final parsed = AppCurrency.tryParse(rawCurrency);

    if (parsed != null) {
      return ExpenseDto(
        id: documentId,
        userId: map['userId'] ?? '',
        amount: (map['amount'] ?? 0).toDouble(),
        currency: parsed,
        category: map['category'] ?? '',
        dateMilliseconds: map['date'] ?? 0,
        description: map['description'] ?? '',
        kind: kind,
      );
    }

    final rawDescription = (map['description'] ?? '') as String;
    final decoded = decodeTitle(rawDescription);

    return ExpenseDto(
      id: documentId,
      userId: map['userId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      currency: decoded.currency,
      category: map['category'] ?? '',
      dateMilliseconds: map['date'] ?? 0,
      description: decoded.description,
      kind: kind,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amount': amount,
      'currency': currency.code,
      'category': category,
      'date': dateMilliseconds,
      'description': description,
      'kind': kind.apiValue,
    };
  }

  Expense toEntity() {
    return Expense(
      id: id,
      userId: userId,
      amount: amount,
      currency: currency,
      category: category,
      date: DateTime.fromMillisecondsSinceEpoch(dateMilliseconds),
      description: description,
      kind: kind,
    );
  }

  factory ExpenseDto.fromEntity(Expense expense) {
    return ExpenseDto(
      id: expense.id,
      userId: expense.userId,
      amount: expense.amount,
      currency: expense.currency,
      category: expense.category,
      dateMilliseconds: expense.date.millisecondsSinceEpoch,
      description: expense.description,
      kind: expense.kind,
    );
  }

  factory ExpenseDto.fromApiJson(Map<String, dynamic> json, String userId) {
    final rawTitle = (json['title'] ?? '') as String;
    final explicit = AppCurrency.tryParse(json['currency'] as String?);
    final decoded = decodeTitle(rawTitle);

    return ExpenseDto(
      id: json['id']?.toString() ?? '',
      userId: userId,
      amount: (json['amount'] ?? 0).toDouble(),
      currency: explicit ?? decoded.currency,
      category: json['category'] ?? '',
      dateMilliseconds:
          DateTime.parse(json['date'] as String).millisecondsSinceEpoch,
      description: explicit != null ? rawTitle : decoded.description,
      kind: TransactionKind.fromApi(json['kind']),
    );
  }

  Map<String, dynamic> toApiJson() {
    // Send the user's calendar day as UTC noon so month budgets don't
    // shift (e.g. TR midnight → previous UTC day/month).
    final local = DateTime.fromMillisecondsSinceEpoch(dateMilliseconds);
    final budgetDay = DateTime.utc(local.year, local.month, local.day, 12);

    return {
      'title': encodeTitle(
        description: description,
        currency: currency,
        category: category,
      ),
      'amount': amount,
      'date': budgetDay.toIso8601String(),
      'category': category,
      'kind': kind.apiValue,
    };
  }
}
