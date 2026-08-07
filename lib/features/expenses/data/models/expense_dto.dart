import '../../../../core/constants/expense_categories.dart';
import '../../../../core/currency/app_currency.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/transaction_kind.dart';

/// Maps domain [Expense] to API / Hive representations.
///
/// Prefer API `currency` field. Legacy titles may still be `[USD] description`
/// — decode only as fallback when currency is missing.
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

  /// Legacy title encoding only.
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
      description: _unescapeBody(match.group(2) ?? ''),
      migrated: false,
    );
  }

  static String _escapeBody(String body) {
    if (_currencyTitlePattern.hasMatch(body)) {
      return body.replaceFirst('[', '［').replaceFirst(']', '］');
    }
    return body;
  }

  static String _unescapeBody(String body) {
    if (body.startsWith('［') && body.contains('］')) {
      return body.replaceFirst('［', '[').replaceFirst('］', ']');
    }
    return body;
  }

  /// Plain description for API title (currency is a separate field).
  static String plainTitle({
    required String description,
    required String category,
  }) {
    final trimmed = description.trim();
    if (trimmed.isNotEmpty) return _escapeBody(trimmed);
    if (category.trim().isNotEmpty) return category.trim();
    return ExpenseCategories.defaultTitleFallback;
  }

  @Deprecated('Use plainTitle + currency field')
  static String encodeTitle({
    required String description,
    required AppCurrency currency,
    required String category,
  }) {
    final body = plainTitle(description: description, category: category);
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
      description: explicit != null
          ? (decoded.migrated ? rawTitle : decoded.description)
          : decoded.description,
      kind: TransactionKind.fromApi(json['kind']),
    );
  }

  Map<String, dynamic> toApiJson() {
    final local = DateTime.fromMillisecondsSinceEpoch(dateMilliseconds);
    final budgetDay = DateTime.utc(local.year, local.month, local.day, 12);

    return {
      'title': plainTitle(description: description, category: category),
      'amount': amount,
      'date': budgetDay.toIso8601String(),
      'category': category,
      'currency': currency.code,
      'kind': kind.apiValue,
    };
  }
}
