import 'package:expense_tracker/core/notifications/reminder_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  test('nextDaily keeps later today when still ahead', () {
    final from = tz.TZDateTime(tz.local, 2026, 8, 4, 10, 0);
    final next = ReminderSchedule.nextDaily(
      location: tz.local,
      hour: 20,
      from: from,
    );
    expect(next.year, 2026);
    expect(next.month, 8);
    expect(next.day, 4);
    expect(next.hour, 20);
  });

  test('nextDaily rolls to tomorrow when hour already passed', () {
    final from = tz.TZDateTime(tz.local, 2026, 8, 4, 21, 0);
    final next = ReminderSchedule.nextDaily(
      location: tz.local,
      hour: 20,
      from: from,
    );
    expect(next.day, 5);
    expect(next.hour, 20);
  });

  test('formatHourLabel pads hour', () {
    expect(ReminderSchedule.formatHourLabel(9), '09:00');
    expect(ReminderSchedule.formatHourLabel(20), '20:00');
  });
}
