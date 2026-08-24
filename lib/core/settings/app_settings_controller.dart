import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../l10n/app_locale.dart';
import '../l10n/l10n_ext.dart';
import '../notifications/notification_service.dart';

/// App-level preferences. Currency is NOT stored here — it belongs on each expense.
class AppSettingsController extends GetxController {
  static const _boxName = 'app_settings';
  static const _themeKey = 'theme_mode';
  static const _localeKey = 'locale';
  static const _dailyReminderKey = 'daily_reminder_enabled';
  static const _dailyReminderHourKey = 'daily_reminder_hour';
  static const _budgetAlertsKey = 'budget_alerts_enabled';

  late Box _box;

  final themeMode = ThemeMode.dark.obs;

  /// `null` = follow device locale (resolved against [AppLocale.supported]).
  final localeOverride = Rxn<Locale>();

  final dailyReminderEnabled = false.obs;
  final dailyReminderHour = 20.obs;
  final budgetAlertsEnabled = true.obs;

  Future<AppSettingsController> init() async {
    _box = await Hive.openBox(_boxName);
    final storedTheme = _box.get(_themeKey) as String?;
    themeMode.value = switch (storedTheme) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    localeOverride.value =
        AppLocale.parseStored(_box.get(_localeKey) as String?);
    dailyReminderEnabled.value =
        _box.get(_dailyReminderKey, defaultValue: false) as bool;
    dailyReminderHour.value =
        (_box.get(_dailyReminderHourKey, defaultValue: 20) as num)
            .toInt()
            .clamp(0, 23);
    budgetAlertsEnabled.value =
        _box.get(_budgetAlertsKey, defaultValue: true) as bool;
    return this;
  }

  /// Locale passed to [GetMaterialApp]. `null` lets Flutter use device locale.
  Locale? get materialLocale => localeOverride.value;

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    await _box.put(
      _themeKey,
      switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.system => 'system',
        ThemeMode.dark => 'dark',
      },
    );
    Get.changeThemeMode(mode);
  }

  Future<void> toggleDarkMode() async {
    final next =
        themeMode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  /// Pass `null` for system/device language.
  Future<void> setLocaleOverride(Locale? locale) async {
    localeOverride.value = locale;
    await _box.put(_localeKey, AppLocale.store(locale));
    Get.updateLocale(locale ?? Get.deviceLocale ?? AppLocale.turkish);
  }

  Future<void> setDailyReminderEnabled(bool enabled) async {
    if (enabled && Get.isRegistered<NotificationService>()) {
      final granted =
          await Get.find<NotificationService>().requestPermission();
      if (!granted) {
        final l10n = l10nOf();
        Get.snackbar(
          l10n.permissionRequired,
          l10n.notificationPermissionDenied,
          snackPosition: SnackPosition.BOTTOM,
        );
        dailyReminderEnabled.value = false;
        await _box.put(_dailyReminderKey, false);
        return;
      }
    }

    dailyReminderEnabled.value = enabled;
    await _box.put(_dailyReminderKey, enabled);
    await _syncReminder();
  }

  Future<void> setDailyReminderHour(int hour) async {
    dailyReminderHour.value = hour.clamp(0, 23);
    await _box.put(_dailyReminderHourKey, dailyReminderHour.value);
    if (dailyReminderEnabled.value) {
      await _syncReminder();
    }
  }

  Future<void> setBudgetAlertsEnabled(bool enabled) async {
    if (enabled && Get.isRegistered<NotificationService>()) {
      final granted =
          await Get.find<NotificationService>().requestPermission();
      if (!granted) {
        final l10n = l10nOf();
        Get.snackbar(
          l10n.permissionRequired,
          l10n.notificationPermissionDenied,
          snackPosition: SnackPosition.BOTTOM,
        );
        budgetAlertsEnabled.value = false;
        await _box.put(_budgetAlertsKey, false);
        return;
      }
    }

    budgetAlertsEnabled.value = enabled;
    await _box.put(_budgetAlertsKey, enabled);
  }

  Future<void> syncNotificationsFromPrefs() async {
    await _syncReminder();
  }

  Future<void> _syncReminder() async {
    if (!Get.isRegistered<NotificationService>()) return;
    await Get.find<NotificationService>().syncDailyReminder(
      enabled: dailyReminderEnabled.value,
      hour: dailyReminderHour.value,
    );
  }
}
