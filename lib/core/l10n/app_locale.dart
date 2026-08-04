import 'package:flutter/material.dart';

/// Supported UI locales. `null` means follow the device locale.
abstract final class AppLocale {
  static const turkish = Locale('tr');
  static const english = Locale('en');

  static const supported = <Locale>[turkish, english];

  static Locale? parseStored(String? code) {
    return switch (code) {
      'tr' => turkish,
      'en' => english,
      'system' || null => null,
      _ => null,
    };
  }

  static String store(Locale? locale) {
    if (locale == null) return 'system';
    return locale.languageCode;
  }
}
