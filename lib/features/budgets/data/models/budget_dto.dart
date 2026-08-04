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
    return BudgetDto(
      id: json['id']?.toString() ?? '',
      category: (json['category'] ?? '') as String,
      limitAmount: (json['limitAmount'] ?? 0).toDouble(),
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      spentAmount: (json['spentAmount'] ?? 0).toDouble(),
      remainingAmount: (json['remainingAmount'] ?? 0).toDouble(),
      isOverBudget: (json['isOverBudget'] ?? false) as bool,
    );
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
