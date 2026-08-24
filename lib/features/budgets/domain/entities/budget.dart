import '../../../../l10n/app_localizations.dart';

class Budget {
  final String id;
  final String category;
  final double limitAmount;
  final int year;
  final int month;
  final double spentAmount;
  final double remainingAmount;
  final bool isOverBudget;

  const Budget({
    required this.id,
    required this.category,
    required this.limitAmount,
    required this.year,
    required this.month,
    required this.spentAmount,
    required this.remainingAmount,
    required this.isOverBudget,
  });

  bool get isOverall => category.trim().isEmpty;

  String displayCategory(AppLocalizations l10n) =>
      isOverall ? l10n.overallBudget : category;

  double get progress {
    if (limitAmount <= 0) return 0;
    return (spentAmount / limitAmount).clamp(0, 1.5);
  }
}
