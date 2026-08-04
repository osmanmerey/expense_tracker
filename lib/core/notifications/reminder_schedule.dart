import 'package:timezone/timezone.dart' as tz;

/// Pure helpers for daily reminder times (unit-testable, no plugin calls).
abstract final class ReminderSchedule {
  /// Next wall-clock occurrence of [hour]:[minute] in [location].
  /// If that time already passed today, returns tomorrow.
  static tz.TZDateTime nextDaily({
    required tz.Location location,
    required int hour,
    int minute = 0,
    tz.TZDateTime? from,
  }) {
    final safeHour = hour.clamp(0, 23);
    final safeMinute = minute.clamp(0, 59);
    final now = from ?? tz.TZDateTime.now(location);
    var scheduled = tz.TZDateTime(
      location,
      now.year,
      now.month,
      now.day,
      safeHour,
      safeMinute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  static String formatHourLabel(int hour) {
    final h = hour.clamp(0, 23);
    return '${h.toString().padLeft(2, '0')}:00';
  }
}
