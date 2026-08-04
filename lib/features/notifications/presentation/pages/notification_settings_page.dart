import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/l10n/l10n_ext.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/notifications/reminder_schedule.dart';
import '../../../../core/settings/app_settings_controller.dart';
import '../../../../core/widgets/animated_mesh_background.dart';

/// Named-route screen for local notification preferences.
class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final settings = Get.find<AppSettingsController>();
    final notifications = Get.find<NotificationService>();

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
      ),
      body: AnimatedMeshBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(
              l10n.sectionReminders,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Obx(() {
                final enabled = settings.dailyReminderEnabled.value;
                final hour = settings.dailyReminderHour.value;
                return Column(
                  children: [
                    SwitchListTile(
                      secondary: Icon(
                        Icons.alarm_outlined,
                        color: colors.primary,
                      ),
                      title: Text(
                        l10n.dailyReminder,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        enabled
                            ? l10n.everyDayAt(
                                ReminderSchedule.formatHourLabel(hour),
                              )
                            : l10n.off,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      value: enabled,
                      onChanged: settings.setDailyReminderEnabled,
                    ),
                    if (enabled)
                      ListTile(
                        leading: Icon(
                          Icons.schedule_outlined,
                          color: colors.primary,
                        ),
                        title: Text(l10n.hour),
                        subtitle: Text(
                          ReminderSchedule.formatHourLabel(hour),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _pickHour(context, settings),
                      ),
                  ],
                );
              }),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.sectionBudget,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Obx(() {
                return SwitchListTile(
                  secondary: Icon(
                    Icons.notifications_active_outlined,
                    color: colors.primary,
                  ),
                  title: Text(
                    l10n.budgetOverAlert,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    l10n.budgetOverAlertSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  value: settings.budgetAlertsEnabled.value,
                  onChanged: settings.setBudgetAlertsEnabled,
                );
              }),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.sectionTest,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(Icons.campaign_outlined, color: colors.primary),
                title: Text(l10n.sendTestNotification),
                subtitle: Text(
                  notifications.isReady
                      ? l10n.testNotificationSubtitle
                      : l10n.testNotificationLimited,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                onTap: () async {
                  await notifications.requestPermission();
                  await notifications.showTestNotification();
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.notificationsFooter,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickHour(
    BuildContext context,
    AppSettingsController settings,
  ) async {
    final initial = TimeOfDay(hour: settings.dailyReminderHour.value, minute: 0);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      await settings.setDailyReminderHour(picked.hour);
    }
  }
}
