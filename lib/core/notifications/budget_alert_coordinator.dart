import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/budgets/domain/entities/budget.dart';
import '../../features/budgets/domain/repositories/i_budget_repository.dart';
import '../l10n/l10n_ext.dart';
import '../settings/app_settings_controller.dart';
import 'notification_service.dart';

/// Checks current-month budgets and fires a local alert once per over-budget
/// item per calendar day (deduped in Hive).
class BudgetAlertCoordinator {
  static const _boxName = 'budget_alert_dedupe';

  final IBudgetRepository _budgets;
  final AppSettingsController _settings;
  final NotificationService _notifications;

  BudgetAlertCoordinator(this._budgets, this._settings, this._notifications);

  Future<void> checkCurrentMonth() async {
    if (!_settings.budgetAlertsEnabled.value) return;

    final now = DateTime.now();
    List<Budget> list;
    try {
      list = await _budgets.getBudgets(year: now.year, month: now.month);
    } catch (_) {
      return;
    }

    await notifyForOverBudgets(list, now: now);
  }

  /// Extracted for tests — no repository I/O.
  Future<void> notifyForOverBudgets(
    List<Budget> list, {
    DateTime? now,
  }) async {
    if (!_settings.budgetAlertsEnabled.value) return;

    final day = now ?? DateTime.now();
    final dayKey =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final box = await Hive.openBox(_boxName);

    for (final budget in list.where((b) => b.isOverBudget)) {
      final key = '${budget.id}_$dayKey';
      if (box.get(key) == true) continue;

      final over = budget.spentAmount - budget.limitAmount;
      final l10n = l10nOf();
      await _notifications.showBudgetAlert(
        categoryLabel: budget.displayCategory(l10n),
        detail: 'Limit aşıldı (~${over.toStringAsFixed(0)} fazla)',
      );
      await box.put(key, true);

      // One OS notification slot — stop after first new alert today.
      break;
    }
  }

  static BudgetAlertCoordinator? tryFind() {
    if (!Get.isRegistered<BudgetAlertCoordinator>()) return null;
    return Get.find<BudgetAlertCoordinator>();
  }
}
