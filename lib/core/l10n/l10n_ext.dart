import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Resolve localizations from GetX when no [BuildContext] is handy.
AppLocalizations l10nOf() {
  try {
    final ctx = Get.context;
    if (ctx != null) {
      return AppLocalizations.of(ctx);
    }
  } catch (_) {
    // WidgetsBinding may be unavailable in unit tests / early startup.
  }
  final locale = Get.locale ?? Get.deviceLocale ?? const Locale('tr');
  return lookupAppLocalizations(locale);
}
