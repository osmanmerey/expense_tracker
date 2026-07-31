import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/currency/app_currency.dart';
import '../../../../core/currency/fixed_exchange_rates.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/expense.dart';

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

  final grandTotal =
      totals.values.fold<double>(0, (s, v) => s + v);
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
                  'Henüz grafik oluşturmak için yeterli veri yok.',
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
                'Kategorilere göre',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                FixedExchangeRates.chartDisclosure,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final chartSize = math.min(160.0, constraints.maxWidth * 0.42);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: chartSize,
                        height: chartSize,
                        child: GestureDetector(
                          onTapDown: (details) {
                            final category = _hitTestSlice(
                              details.localPosition,
                              Size(chartSize, chartSize),
                              slices,
                            );
                            setState(() => _selectedCategory = category);
                          },
                          child: CustomPaint(
                            painter: _DonutPainter(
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
                                      selected?.category ??
                                          'Sabit kur üzerinden',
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

  String? _hitTestSlice(
    Offset local,
    Size size,
    List<CategoryChartSlice> slices,
  ) {
    final center = Offset(size.width / 2, size.height / 2);
    final dx = local.dx - center.dx;
    final dy = local.dy - center.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    final radius = math.min(size.width, size.height) / 2;
    final inner = radius * 0.55;
    if (distance < inner || distance > radius) return null;

    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += math.pi * 2;

    final total =
        slices.fold<double>(0, (s, e) => s + e.amountInTry);
    var start = 0.0;
    for (final slice in slices) {
      final sweep = (slice.amountInTry / total) * math.pi * 2;
      if (angle >= start && angle < start + sweep) {
        return slice.category;
      }
      start += sweep;
    }
    return slices.last.category;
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

class _DonutPainter extends CustomPainter {
  final List<CategoryChartSlice> slices;
  final String? selectedCategory;
  final Color trackColor;
  final Color separatorColor;

  _DonutPainter({
    required this.slices,
    required this.selectedCategory,
    required this.trackColor,
    required this.separatorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final stroke = radius * 0.32;
    final rect = Rect.fromCircle(center: center, radius: radius - stroke / 2);

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    final total = slices.fold<double>(0, (s, e) => s + e.amountInTry);
    if (total <= 0) return;

    // Gap between slices so adjacent hues stay distinct.
    const gap = 0.035;
    var start = -math.pi / 2;
    for (final slice in slices) {
      final sweep = (slice.amountInTry / total) * math.pi * 2;
      final drawSweep = math.max(0.0, sweep - gap);
      final selected = slice.category == selectedCategory;
      final paint = Paint()
        ..color = selected
            ? slice.color
            : slice.color.withValues(alpha: selectedCategory == null ? 1 : 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? stroke + 5 : stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start + gap / 2, drawSweep, false, paint);

      if (selected) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          drawSweep,
          false,
          Paint()
            ..color = separatorColor.withValues(alpha: 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.butt,
        );
      }

      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.slices != slices ||
      oldDelegate.selectedCategory != selectedCategory ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.separatorColor != separatorColor;
}
