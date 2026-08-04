import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/l10n/app_locale.dart';
import '../../../../core/l10n/l10n_ext.dart';
import '../../../../core/settings/app_settings_controller.dart';
import '../../../../core/widgets/animated_mesh_background.dart';

/// Named-route screen to pick UI language (TR / EN / system).
class LanguageSettingsPage extends StatelessWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final settings = Get.find<AppSettingsController>();

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(l10n.languagePageTitle),
      ),
      body: AnimatedMeshBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(
              l10n.languagePageSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Obx(() {
                final selected = settings.localeOverride.value;
                return Column(
                  children: [
                    RadioListTile<String>(
                      value: 'system',
                      groupValue: AppLocale.store(selected),
                      onChanged: (_) => settings.setLocaleOverride(null),
                      title: Text(l10n.languageSystem),
                      secondary: Icon(
                        Icons.phone_android_outlined,
                        color: colors.primary,
                      ),
                    ),
                    RadioListTile<String>(
                      value: 'tr',
                      groupValue: AppLocale.store(selected),
                      onChanged: (_) =>
                          settings.setLocaleOverride(AppLocale.turkish),
                      title: Text(l10n.languageTurkish),
                      secondary: Icon(
                        Icons.translate,
                        color: colors.primary,
                      ),
                    ),
                    RadioListTile<String>(
                      value: 'en',
                      groupValue: AppLocale.store(selected),
                      onChanged: (_) =>
                          settings.setLocaleOverride(AppLocale.english),
                      title: Text(l10n.languageEnglish),
                      secondary: Icon(
                        Icons.translate,
                        color: colors.primary,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
