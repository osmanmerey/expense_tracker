import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/expense_categories.dart';
import '../../../../core/currency/app_currency.dart';
import '../../../../core/l10n/l10n_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/animated_mesh_background.dart';
import '../../domain/entities/budget.dart';
import '../controllers/budget_controller.dart';

class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key});

  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage> {
  @override
  void initState() {
    super.initState();
    // Refresh spent totals whenever the page is opened (after new expenses).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<BudgetController>()) {
        Get.find<BudgetController>().loadBudgets();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BudgetController>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(l10n.budgetsTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBudgetSheet(context, controller),
        icon: const Icon(Icons.add),
        label: Text(l10n.addBudget),
      ),
      body: AnimatedMeshBackground(
        child: Column(
          children: [
            Obx(() {
              final monthLabel = DateFormat.yMMMM(l10n.localeName).format(
                DateTime(controller.year.value, controller.month.value),
              );
              return Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => controller.shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        monthLabel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => controller.shiftMonth(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              );
            }),
            Expanded(
              child: Obx(() {
                switch (controller.viewState.value) {
                  case BudgetViewState.loading:
                    return const Center(child: CircularProgressIndicator());
                  case BudgetViewState.error:
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              controller.errorMessage.value,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: controller.loadBudgets,
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    );
                  case BudgetViewState.empty:
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.noBudgetsThisMonth,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  case BudgetViewState.success:
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: controller.budgets.length,
                      itemBuilder: (context, index) {
                        final budget = controller.budgets[index];
                        return _BudgetCard(
                          budget: budget,
                          onEdit: () => _showBudgetSheet(
                            context,
                            controller,
                            existing: budget,
                          ),
                          onDelete: () =>
                              controller.deleteBudget(budget.id),
                        );
                      },
                    );
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBudgetSheet(
    BuildContext context,
    BudgetController controller, {
    Budget? existing,
  }) async {
    final amountCtrl = TextEditingController(
      text: existing != null ? existing.limitAmount.toString() : '',
    );
    var category = existing?.category ?? '';
    final isOverall = existing?.isOverall ?? true;
    var useOverall = isOverall || (existing == null);
    final categories = ExpenseCategories.expense;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottom = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null
                        ? context.l10n.addBudget
                        : context.l10n.update,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(context.l10n.overall),
                        selected: useOverall,
                        onSelected: (_) =>
                            setSheetState(() => useOverall = true),
                      ),
                      ChoiceChip(
                        label: Text(context.l10n.category),
                        selected: !useOverall,
                        onSelected: (_) {
                          setSheetState(() {
                            useOverall = false;
                            if (category.isEmpty) {
                              category = categories.first;
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  if (!useOverall) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((c) {
                        return ChoiceChip(
                          label: Text(c),
                          selected: category == c,
                          onSelected: (_) =>
                              setSheetState(() => category = c),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Limit (TRY)',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Obx(() {
                    final saving = controller.isSaving.value;
                    return FilledButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final ok = await controller.saveBudget(
                                existingId: existing?.id,
                                category: useOverall ? '' : category,
                                amountText: amountCtrl.text,
                              );
                              if (ok && ctx.mounted) {
                                Navigator.of(ctx).pop();
                              }
                            },
                      child: Text(
                        saving ? context.l10n.saving : context.l10n.save,
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final Budget budget;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetCard({
    required this.budget,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final progress = budget.progress.clamp(0.0, 1.0);
    final over = budget.isOverBudget;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    budget.displayCategory(l10n),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.update,
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline, color: colors.error),
                  tooltip: l10n.delete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: over ? colors.error : colors.primary,
                backgroundColor: colors.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.budgetSpent(
                      AppCurrency.tryLira.format(budget.spentAmount),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  l10n.budgetLimit(
                    AppCurrency.tryLira.format(budget.limitAmount),
                  ),
                  style: AppTypography.price(
                    fontSize: 14,
                    brightness: theme.brightness,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              over
                  ? l10n.budgetOverBy(
                      AppCurrency.tryLira.format(
                        budget.spentAmount - budget.limitAmount,
                      ),
                    )
                  : l10n.budgetRemaining(
                      AppCurrency.tryLira.format(budget.remainingAmount),
                    ),
              style: theme.textTheme.labelMedium?.copyWith(
                color: over ? colors.error : colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
