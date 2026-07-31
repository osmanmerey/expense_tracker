import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Central API configuration.
class ApiConstants {
  ApiConstants._();

  /// - Web / Windows / iOS simulator: localhost
  /// - Android emulator: 10.0.2.2 (host machine loopback)
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5123/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:5123/api';
    return 'http://localhost:5123/api';
  }

  /// Max wait for a single HTTP call before treating it as a timeout.
  static const Duration requestTimeout = Duration(seconds: 15);
}
