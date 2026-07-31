import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// App-level preferences. Currency is NOT stored here — it belongs on each expense.
class AppSettingsController extends GetxController {
  static const _boxName = 'app_settings';
  static const _themeKey = 'theme_mode';

  late Box _box;

  final themeMode = ThemeMode.dark.obs;

  Future<AppSettingsController> init() async {
    _box = await Hive.openBox(_boxName);
    final storedTheme = _box.get(_themeKey) as String?;
    themeMode.value = switch (storedTheme) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    return this;
  }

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
}
