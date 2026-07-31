import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/currency/app_currency.dart';
import '../../../../core/currency/fixed_exchange_rates.dart';
import '../../../../core/settings/app_settings_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/animated_mesh_background.dart';
import '../../domain/entities/expense.dart';
import '../controllers/expense_controller.dart';
import '../widgets/category_pie_chart.dart';
import 'expense_form_page.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Yemek':
        return Icons.restaurant_outlined;
      case 'Ulaşım':
        return Icons.directions_bus_outlined;
      case 'Fatura':
        return Icons.receipt_long_outlined;
      case 'Market':
        return Icons.shopping_cart_outlined;
      default:
        return Icons.payments_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExpenseController>();
    final settings = Get.find<AppSettingsController>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text('Harcamalarım'),
        actions: [
          Obx(() {
            final dark = settings.themeMode.value == ThemeMode.dark;
            return IconButton(
              tooltip: dark ? 'Açık tema' : 'Koyu tema',
              onPressed: () => settings.toggleDarkMode(),
              icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            );
          }),
        ],
      ),
      body: AnimatedMeshBackground(
        child: Obx(() {
          switch (controller.viewState.value) {
            case ViewState.loading:
              return const Center(child: CircularProgressIndicator());

            case ViewState.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_off_outlined,
                          size: 56, color: colors.error),
                      const SizedBox(height: 16),
                      Text(
                        controller.errorMessage.value,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => controller.loadExpenses(),
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                ),
              );

            case ViewState.empty:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long,
                          size: 72, color: colors.outline),
                      const SizedBox(height: 16),
                      Text(
                        'Henüz harcama yok',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'İlk harcamanı ekleyerek takibe başla.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => Get.to(() => const ExpenseFormPage()),
                        icon: const Icon(Icons.add),
                        label: const Text('Harcama Ekle'),
                      ),
                    ],
                  ),
                ),
              );

            case ViewState.stale:
            case ViewState.success:
              final visible = controller.visibleExpenses;
              final isStale = controller.viewState.value == ViewState.stale;
              return _ExpensesScrollBody(
                controller: controller,
                visible: visible,
                isStale: isStale,
                theme: theme,
                colors: colors,
                categoryIcon: _categoryIcon,
                confirmDelete: _confirmDelete,
              );
          }
        }),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const ExpenseFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('Ekle'),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, Expense expense) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Harcamayı sil'),
        content: Text(
          '"${expense.category}" (${expense.currency.code}) kaydını silmek istediğine emin misin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}

/// Single vertical scroll: summary + filters + chart + expense rows.
class _ExpensesScrollBody extends StatelessWidget {
  final ExpenseController controller;
  final List<Expense> visible;
  final bool isStale;
  final ThemeData theme;
  final ColorScheme colors;
  final IconData Function(String) categoryIcon;
  final Future<bool?> Function(BuildContext, Expense) confirmDelete;

  const _ExpensesScrollBody({
    required this.controller,
    required this.visible,
    required this.isStale,
    required this.theme,
    required this.colors,
    required this.categoryIcon,
    required this.confirmDelete,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = theme.brightness;
    final bottomPad = MediaQuery.paddingOf(context).bottom + 96;

    return RefreshIndicator(
      onRefresh: () => controller.loadExpenses(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (isStale)
            SliverToBoxAdapter(
              child: MaterialBanner(
                content: Text(
                  controller.errorMessage.value.isEmpty
                      ? 'Bağlantı yok. Gösterilen veriler güncel olmayabilir.'
                      : controller.errorMessage.value,
                ),
                leading: Icon(
                  Icons.wifi_off,
                  color: colors.onTertiaryContainer,
                ),
                backgroundColor: colors.tertiaryContainer,
                actions: [
                  TextButton(
                    onPressed: () => controller.loadExpenses(),
                    child: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            ),
          SliverToBoxAdapter(
            child: Material(
              color: colors.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Builder(
                  builder: (_) {
                    final totals = controller.totalsByCurrency;
                    final totalTry = controller.totalInTry;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Genel toplam',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppCurrency.tryLira.format(totalTry),
                          style: AppTypography.price(
                            fontSize: 26,
                            color: colors.onSurface,
                            brightness: brightness,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          FixedExchangeRates.totalLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in AppCurrency.values)
                              if ((totals[c] ?? 0) > 0)
                                _CurrencyChip(
                                  label: '${c.code} ${c.format(totals[c]!)}',
                                  color: colors,
                                ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 14,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                FixedExchangeRates.disclosure,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Text(
                              '${visible.length} kayıt',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Builder(
                builder: (_) {
                  final selected = controller.currencyFilter.value;
                  return Row(
                    children: [
                      FilterChip(
                        label: const Text('Tümü'),
                        selected: selected == null,
                        onSelected: (_) => controller.setCurrencyFilter(null),
                      ),
                      const SizedBox(width: 8),
                      for (final c in AppCurrency.values) ...[
                        FilterChip(
                          label: Text(c.code),
                          selected: selected == c,
                          onSelected: (_) => controller.setCurrencyFilter(
                            selected == c ? null : c,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: CategoryPieChart(expenses: visible),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          if (visible.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
                child: Center(
                  child: Text(
                    'Bu para biriminde kayıt yok.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final expense = visible[index];
                  return Dismissible(
                    key: Key(expense.id),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => confirmDelete(context, expense),
                    background: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.error,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Icon(Icons.delete_outline, color: colors.onError),
                    ),
                    onDismissed: (_) async {
                      await controller.deleteExpense(expense.id);
                      Get.snackbar(
                        'Silindi',
                        'Harcama başarıyla silindi.',
                        snackPosition: SnackPosition.BOTTOM,
                        duration: const Duration(seconds: 2),
                      );
                    },
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.categoryColor(
                            expense.category,
                            brightness: brightness,
                          ).withValues(alpha: 0.18),
                          foregroundColor: AppColors.categoryColor(
                            expense.category,
                            brightness: brightness,
                          ),
                          child: Icon(categoryIcon(expense.category), size: 22),
                        ),
                        title: Text(
                          expense.category,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          [
                            '${expense.date.day}.${expense.date.month}.${expense.date.year}',
                            expense.currency.code,
                            if (expense.description.trim().isNotEmpty)
                              expense.description.trim(),
                          ].join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        trailing: Text(
                          expense.currency.format(expense.amount),
                          textAlign: TextAlign.right,
                          style: AppTypography.price(
                            fontSize: 16,
                            brightness: brightness,
                            color: colors.onSurface,
                          ),
                        ),
                        onTap: () => Get.to(
                          () => ExpenseFormPage(expenseToEdit: expense),
                        ),
                      ),
                    ),
                  );
                },
                childCount: visible.length,
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: bottomPad)),
        ],
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  final String label;
  final ColorScheme color;

  const _CurrencyChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.outline),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color.onSurface,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
