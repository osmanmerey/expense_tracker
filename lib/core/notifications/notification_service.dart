import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/l10n_ext.dart';
import '../routes/app_routes.dart';
import 'notification_payloads.dart';
import 'reminder_schedule.dart';

/// Local notifications: daily expense reminder + budget-over alerts.
///
/// Web/desktop may have limited support — failures are swallowed so prefs
/// and the rest of the app keep working.
class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;
  bool get isReady => _ready;

  static const _androidChannelId = 'expense_tracker_alerts';
  static const _androidChannelName = 'Expense Tracker';
  static const _androidChannelDesc =
      'Günlük hatırlatıcı ve bütçe uyarıları';

  Future<NotificationService> init() async {
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        // Fallback: UTC — still schedules, just may be off for local wall clock.
        tz.setLocalLocation(tz.UTC);
      }

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      final ok = await _plugin.initialize(
        settings: const InitializationSettings(
          android: android,
          iOS: darwin,
          macOS: darwin,
        ),
        onDidReceiveNotificationResponse: _onTap,
      );

      _ready = ok ?? true;

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            _androidChannelId,
            _androidChannelName,
            description: _androidChannelDesc,
            importance: Importance.defaultImportance,
          ),
        );
      }
    } catch (e, st) {
      debugPrint('NotificationService.init failed: $e\n$st');
      _ready = false;
    }
    return this;
  }

  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      if (kIsWeb) {
        final web = _plugin.resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin>();
        return await web?.requestNotificationsPermission() ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await android?.requestNotificationsPermission() ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        final mac = _plugin.resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>();
        return await mac?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      return true;
    } catch (e) {
      debugPrint('NotificationService.requestPermission failed: $e');
      return false;
    }
  }

  Future<void> syncDailyReminder({
    required bool enabled,
    required int hour,
  }) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: NotificationIds.dailyReminder);
      if (!enabled) return;

      final when = ReminderSchedule.nextDaily(
        location: tz.local,
        hour: hour,
      );

      final l10n = l10nOf();
      await _plugin.zonedSchedule(
        id: NotificationIds.dailyReminder,
        title: l10n.notifDailyTitle,
        body: l10n.notifDailyBody,
        scheduledDate: when,
        notificationDetails: _details(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: NotificationPayloads.dailyReminder,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('NotificationService.syncDailyReminder failed: $e');
    }
  }

  Future<void> showBudgetAlert({
    required String categoryLabel,
    required String detail,
  }) async {
    if (!_ready) return;
    try {
      final l10n = l10nOf();
      await _plugin.show(
        id: NotificationIds.budgetAlert,
        title: l10n.notifBudgetTitle,
        body: '$categoryLabel — $detail',
        notificationDetails: _details(importance: Importance.high),
        payload: NotificationPayloads.budgetAlert,
      );
    } catch (e) {
      debugPrint('NotificationService.showBudgetAlert failed: $e');
    }
  }

  Future<void> showTestNotification() async {
    final l10n = l10nOf();
    if (!_ready) {
      Get.snackbar(
        l10n.notifLabel,
        l10n.notifUnsupported,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    try {
      await _plugin.show(
        id: NotificationIds.test,
        title: l10n.notifTestTitle,
        body: l10n.notifTestBody,
        notificationDetails: _details(),
        payload: NotificationPayloads.test,
      );
    } catch (e) {
      Get.snackbar(
        l10n.notifLabel,
        'Gönderilemedi: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  NotificationDetails _details({Importance importance = Importance.defaultImportance}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannelId,
        _androidChannelName,
        channelDescription: _androidChannelDesc,
        importance: importance,
        priority: importance == Importance.high
            ? Priority.high
            : Priority.defaultPriority,
      ),
      iOS: const DarwinNotificationDetails(),
      macOS: const DarwinNotificationDetails(),
    );
  }

  void _onTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == NotificationPayloads.budgetAlert) {
      Get.toNamed(AppRoutes.budgets);
      return;
    }
    if (payload == NotificationPayloads.dailyReminder ||
        payload == NotificationPayloads.test) {
      Get.toNamed(AppRoutes.expenses);
    }
  }
}
