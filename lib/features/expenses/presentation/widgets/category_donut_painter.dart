import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'category_chart_slices.dart';

class CategoryDonutPainter extends CustomPainter {
  final List<CategoryChartSlice> slices;
  final String? selectedCategory;
  final Color trackColor;
  final Color separatorColor;

  CategoryDonutPainter({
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
  bool shouldRepaint(covariant CategoryDonutPainter oldDelegate) =>
      oldDelegate.slices != slices ||
      oldDelegate.selectedCategory != selectedCategory ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.separatorColor != separatorColor;
}

String? hitTestCategorySlice(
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

  final total = slices.fold<double>(0, (s, e) => s + e.amountInTry);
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
