import 'package:flutter/material.dart';

import '../../../../core/currency/fixed_exchange_rates.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/expense.dart';

// Slice model + builder (extracted from category_pie_chart for size/clarity).

class CategoryChartSlice {
  final String category;
  final double amountInTry;
  final double percentage;
  final Color color;

  const CategoryChartSlice({
    required this.category,
    required this.amountInTry,
    required this.percentage,
    required this.color,
  });
}

/// Builds chart slices from TRY-converted category totals.
/// Tiny slices (< [otherThresholdPct]) are merged into "Diğer".
List<CategoryChartSlice> buildCategoryChartSlices(
  List<Expense> expenses, {
  double otherThresholdPct = 3,
  Brightness brightness = Brightness.light,
}) {
  final totals = FixedExchangeRates.categoryTotalsInTry(
    expenses.map(
      (e) => (amount: e.amount, currency: e.currency, category: e.category),
    ),
  );

  final grandTotal = totals.values.fold<double>(0, (s, v) => s + v);
  if (grandTotal <= 0) return const [];

  final raw = totals.entries
      .map(
        (e) => (
          category: e.key,
          amountInTry: e.value,
          percentage: (e.value / grandTotal) * 100,
        ),
      )
      .toList()
    ..sort((a, b) => b.amountInTry.compareTo(a.amountInTry));

  final main = <CategoryChartSlice>[];
  var otherAmount = 0.0;

  for (final row in raw) {
    if (row.percentage < otherThresholdPct && raw.length > 1) {
      otherAmount += row.amountInTry;
    } else {
      main.add(
        CategoryChartSlice(
          category: row.category,
          amountInTry: row.amountInTry,
          percentage: row.percentage,
          color: AppColors.categoryColor(row.category, brightness: brightness),
        ),
      );
    }
  }

  if (otherAmount > 0) {
    main.add(
      CategoryChartSlice(
        category: 'Diğer',
        amountInTry: otherAmount,
        percentage: (otherAmount / grandTotal) * 100,
        color: AppColors.categoryColor('Diğer', brightness: brightness),
      ),
    );
  }

  return main;
}
