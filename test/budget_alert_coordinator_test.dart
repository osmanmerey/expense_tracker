import 'dart:io';

import 'package:expense_tracker/core/notifications/budget_alert_coordinator.dart';
import 'package:expense_tracker/core/notifications/notification_service.dart';
import 'package:expense_tracker/core/settings/app_settings_controller.dart';
import 'package:expense_tracker/features/budgets/domain/entities/budget.dart';
import 'package:expense_tracker/features/budgets/domain/repositories/i_budget_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

class _FakeBudgets implements IBudgetRepository {
  @override
  Future<Budget> createBudget({
    required String category,
    required double limitAmount,
    required int year,
    required int month,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> deleteBudget(String id) => throw UnimplementedError();

  @override
  Future<List<Budget>> getBudgets({required int year, required int month}) async =>
      [];

  @override
  Future<void> updateBudget({
    required String id,
    required String category,
    required double limitAmount,
    required int year,
    required int month,
  }) =>
      throw UnimplementedError();
}

class _RecordingNotifications extends NotificationService {
  final alerts = <String>[];

  @override
  Future<NotificationService> init() async => this;

  @override
  bool get isReady => true;

  @override
  Future<void> showBudgetAlert({
    required String categoryLabel,
    required String detail,
  }) async {
    alerts.add(categoryLabel);
  }
}

void main() {
  late Directory tempDir;
  late AppSettingsController settings;
  late _RecordingNotifications notifications;
  late BudgetAlertCoordinator coordinator;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('hive_budget_alert_');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  setUp(() async {
    Get.testMode = true;
    if (await Hive.boxExists('budget_alert_dedupe')) {
      await Hive.deleteBoxFromDisk('budget_alert_dedupe');
    }
    if (await Hive.boxExists('app_settings')) {
      await Hive.deleteBoxFromDisk('app_settings');
    }
    settings = AppSettingsController();
    await settings.init();
    settings.budgetAlertsEnabled.value = true;
    notifications = _RecordingNotifications();
    coordinator = BudgetAlertCoordinator(
      _FakeBudgets(),
      settings,
      notifications,
    );
  });

  tearDown(Get.reset);

  test('fires once for over-budget and dedupes same day', () async {
    final day = DateTime(2026, 8, 4);
    final budgets = [
      const Budget(
        id: 'b1',
        category: 'Yemek',
        limitAmount: 100,
        year: 2026,
        month: 8,
        spentAmount: 150,
        remainingAmount: -50,
        isOverBudget: true,
      ),
    ];

    await coordinator.notifyForOverBudgets(budgets, now: day);
    expect(notifications.alerts, ['Yemek']);

    await coordinator.notifyForOverBudgets(budgets, now: day);
    expect(notifications.alerts, hasLength(1));
  });

  test('skips when budget alerts disabled', () async {
    settings.budgetAlertsEnabled.value = false;
    await coordinator.notifyForOverBudgets([
      const Budget(
        id: 'b1',
        category: '',
        limitAmount: 10,
        year: 2026,
        month: 8,
        spentAmount: 99,
        remainingAmount: -89,
        isOverBudget: true,
      ),
    ], now: DateTime(2026, 8, 4));
    expect(notifications.alerts, isEmpty);
  });
}
