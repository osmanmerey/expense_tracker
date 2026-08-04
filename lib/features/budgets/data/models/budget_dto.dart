import '../../domain/entities/budget.dart';

class BudgetDto {
  final String id;
  final String category;
  final double limitAmount;
  final int year;
  final int month;
  final double spentAmount;
  final double remainingAmount;
  final bool isOverBudget;

  const BudgetDto({
    required this.id,
    required this.category,
    required this.limitAmount,
    required this.year,
    required this.month,
    required this.spentAmount,
    required this.remainingAmount,
    required this.isOverBudget,
  });

  factory BudgetDto.fromApiJson(Map<String, dynamic> json) {
    final limit = _asDouble(json['limitAmount']);
    final spent = _asDouble(json['spentAmount']);
    final remaining = json.containsKey('remainingAmount')
        ? _asDouble(json['remainingAmount'])
        : limit - spent;
    final over = json['isOverBudget'] is bool
        ? json['isOverBudget'] as bool
        : spent > limit;

    return BudgetDto(
      id: json['id']?.toString() ?? '',
      category: (json['category'] ?? '') as String,
      limitAmount: limit,
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      spentAmount: spent,
      remainingAmount: remaining,
      isOverBudget: over,
    );
  }

  static double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  Budget toEntity() => Budget(
        id: id,
        category: category,
        limitAmount: limitAmount,
        year: year,
        month: month,
        spentAmount: spentAmount,
        remainingAmount: remainingAmount,
        isOverBudget: isOverBudget,
      );

  Map<String, dynamic> toApiBody() => {
        'category': category,
        'limitAmount': limitAmount,
        'year': year,
        'month': month,
      };
}
