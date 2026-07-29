import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/expense_controller.dart';
import 'expense_form_page.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExpenseController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Harcamalarım'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Obx(
                () => Text(
                  'Toplam: ₺${controller.totalExpense.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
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
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => controller.loadExpenses(),
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            );

          case ViewState.empty:
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Henüz harcama yok.',
                      style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Get.to(() => const ExpenseFormPage()),
                    child: const Text('Harcama Eklemek İster Misin?'),
                  )
                ],
              ),
            );

          case ViewState.stale:
            return Column(
              children: [
                MaterialBanner(
                  content: Text(
                    controller.errorMessage.value.isEmpty
                        ? 'Bağlantı yok. Gösterilen veriler güncel olmayabilir.'
                        : controller.errorMessage.value,
                  ),
                  leading: const Icon(Icons.wifi_off),
                  actions: [
                    TextButton(
                      onPressed: () => controller.loadExpenses(),
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
                Expanded(child: _expenseList(controller)),
              ],
            );

          case ViewState.success:
            return _expenseList(controller);
        }
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const ExpenseFormPage()),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _expenseList(ExpenseController controller) {
    return ListView.builder(
      itemCount: controller.expenses.length,
      itemBuilder: (context, index) {
        final expense = controller.expenses[index];

        return Dismissible(
          key: Key(expense.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) {
            controller.deleteExpense(expense.id);
            Get.snackbar(
              'Silindi',
              'Harcama başarıyla silindi.',
              snackPosition: SnackPosition.BOTTOM,
            );
          },
          child: ListTile(
            title: Text(expense.category),
            subtitle: Text(
                '${expense.date.day}/${expense.date.month}/${expense.date.year} - ${expense.description}'),
            trailing: Text(
              '₺${expense.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            onTap: () =>
                Get.to(() => ExpenseFormPage(expenseToEdit: expense)),
          ),
        );
      },
    );
  }
}
