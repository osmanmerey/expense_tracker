import 'package:expense_tracker/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('known categories keep stable distinct colors', () {
    final yemek = AppColors.categoryColor('Yemek');
    final ulasim = AppColors.categoryColor('Ulaşım');
    final fatura = AppColors.categoryColor('Fatura');

    expect(yemek, AppColors.chartPaletteLight[5]);
    expect(ulasim, AppColors.chartPaletteLight[0]);
    expect(fatura, AppColors.chartPaletteLight[1]);
    expect(yemek, isNot(ulasim));
    expect(ulasim, isNot(fatura));
  });

  test('same category name is deterministic across calls', () {
    final a = AppColors.categoryColor('CustomCat');
    final b = AppColors.categoryColor('CustomCat');
    expect(a, b);
  });

  test('dark palette differs from light for visibility', () {
    final light = AppColors.categoryColor('Yemek', brightness: Brightness.light);
    final dark = AppColors.categoryColor('Yemek', brightness: Brightness.dark);
    expect(light, isNot(dark));
    expect(dark, AppColors.chartPaletteDark[5]);
  });
}
