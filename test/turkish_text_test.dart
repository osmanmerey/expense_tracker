import 'package:expense_tracker/core/utils/turkish_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('turkishLower maps İ/I correctly', () {
    expect(turkishLower('İSTANBUL'), 'istanbul');
    expect(turkishLower('Iğdır'), 'ığdır');
  });

  test('turkishContains finds İSTANBUL with istanbul query', () {
    expect(turkishContains('Kategori: İSTANBUL', 'istanbul'), isTrue);
    expect(turkishContains('Yemek', 'yemek'), isTrue);
    expect(turkishContains('Market', 'xyz'), isFalse);
  });
}
