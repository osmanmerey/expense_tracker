/// Payload strings used when the user taps a local notification.
abstract final class NotificationPayloads {
  static const dailyReminder = 'daily_reminder';
  static const budgetAlert = 'budget_alert';
  static const test = 'test_notification';
}

/// Stable notification IDs (one slot per purpose).
abstract final class NotificationIds {
  static const dailyReminder = 1001;
  static const budgetAlert = 1002;
  static const test = 1003;
}
