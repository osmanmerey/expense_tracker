/// Turkish-aware lowercase for search (İ/I/ı/i).
String turkishLower(String input) {
  final buffer = StringBuffer();
  for (final unit in input.runes) {
    final ch = String.fromCharCode(unit);
    switch (ch) {
      case 'I':
        buffer.write('ı');
      case 'İ':
        buffer.write('i');
      default:
        buffer.write(ch.toLowerCase());
    }
  }
  return buffer.toString();
}

bool turkishContains(String haystack, String needle) {
  final q = turkishLower(needle.trim());
  if (q.isEmpty) return true;
  return turkishLower(haystack).contains(q);
}
