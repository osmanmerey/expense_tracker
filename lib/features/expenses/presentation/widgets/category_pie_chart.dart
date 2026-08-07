import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/currency/app_currency.dart';
import '../../../../core/currency/fixed_exchange_rates.dart';
import '../../../../core/l10n/l10n_ext.dart';
import '../../domain/entities/expense.dart';
import 'category_chart_slices.dart';
import 'category_donut_painter.dart';

export 'category_chart_slices.dart';

/// Professional donut chart: slices sized by fixed-rate TRY equivalents.
class CategoryPieChart extends StatefulWidget {
  final List<Expense> expenses;

  const CategoryPieChart({super.key, required this.expenses});

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final slices = buildCategoryChartSlices(
      widget.expenses,
      brightness: theme.brightness,
    );
    final totalInTry = FixedExchangeRates.totalInTry(
      widget.expenses.map((e) => (amount: e.amount, currency: e.currency)),
    );

    if (slices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              children: [
                Icon(Icons.pie_chart_outline, size: 40, color: colors.outline),
                const SizedBox(height: 12),
                Text(
                  l10n.chartEmptyHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    CategoryChartSlice? selected;
    for (final slice in slices) {
      if (slice.category == _selectedCategory) {
        selected = slice;
        break;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.chartByCategory,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final chartSize =
                      math.min(160.0, constraints.maxWidth * 0.42);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: chartSize,
                        height: chartSize,
                        child: GestureDetector(
                          onTapDown: (details) {
                            final category = hitTestCategorySlice(
                              details.localPosition,
                              Size(chartSize, chartSize),
                              slices,
                            );
                            setState(() => _selectedCategory = category);
                          },
                          child: CustomPaint(
                            painter: CategoryDonutPainter(
                              slices: slices,
                              selectedCategory: _selectedCategory,
                              trackColor: colors.outlineVariant
                                  .withValues(alpha: 0.35),
                              separatorColor: colors.surface,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      selected != null
                                          ? AppCurrency.tryLira
                                              .format(selected.amountInTry)
                                          : AppCurrency.tryLira
                                              .format(totalInTry),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colors.onSurface,
                                        fontSize: chartSize < 140 ? 12 : 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      selected?.category ?? l10n.chartTotal,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          children: [
                            for (final slice in slices)
                              _LegendRow(
                                slice: slice,
                                selected: _selectedCategory == slice.category,
                                onTap: () => setState(
                                  () => _selectedCategory =
                                      _selectedCategory == slice.category
                                          ? null
                                          : slice.category,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (selected != null) ...[
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            size: 18, color: colors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${selected.category}: '
                            '${AppCurrency.tryLira.format(selected.amountInTry)} '
                            '(${selected.percentage.toStringAsFixed(1)}%)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final CategoryChartSlice slice;
  final bool selected;
  final VoidCallback onTap;

  const _LegendRow({
    required this.slice,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: slice.color,
                shape: BoxShape.circle,
                border: selected
                    ? Border.all(color: colors.onSurface, width: 1.5)
                    : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                slice.category,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${slice.percentage.toStringAsFixed(0)}%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 72),
              child: Text(
                AppCurrency.tryLira.format(slice.amountInTry),
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
