import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Central API configuration.
class ApiConstants {
  ApiConstants._();

  /// Override at build time, e.g.:
  /// `flutter run --dart-define=API_BASE_URL=https://api.example.com/api`
  ///
  /// Default stays HTTP localhost for local debug only. Release builds should
  /// always pass an HTTPS URL via dart-define.
  static const String _definedBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// - Explicit `--dart-define=API_BASE_URL=...` wins
  /// - Web / desktop: localhost
  /// - Android emulator: 10.0.2.2 (host machine loopback)
  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    if (kIsWeb) return 'http://localhost:5123/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:5123/api';
    return 'http://localhost:5123/api';
  }

  /// Max wait for a single HTTP call before treating it as a timeout.
  static const Duration requestTimeout = Duration(seconds: 15);
}
