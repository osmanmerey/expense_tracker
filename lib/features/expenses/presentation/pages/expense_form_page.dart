import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/currency/app_currency.dart';
import '../../../../core/l10n/l10n_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/animated_mesh_background.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/transaction_kind.dart';
import '../controllers/expense_controller.dart';

class ExpenseFormPage extends StatefulWidget {
  final Expense? expenseToEdit;

  const ExpenseFormPage({super.key, this.expenseToEdit});

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late String _selectedCategory;
  late AppCurrency _draftCurrency;
  late DateTime _selectedDate;
  late TransactionKind _kind;

  static const _expenseCategories = [
    'Yemek',
    'Ulaşım',
    'Fatura',
    'Market',
    'Diğer',
  ];

  static const _incomeCategories = [
    'Maaş',
    'Freelance',
    'Yatırım',
    'Hediye',
    'Diğer',
  ];

  List<String> get _categories =>
      _kind == TransactionKind.income ? _incomeCategories : _expenseCategories;

  @override
  void initState() {
    super.initState();
    final existing = widget.expenseToEdit;
    _amountController = TextEditingController(
      text: existing?.amount.toString() ?? '',
    );
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _kind = existing?.kind ?? TransactionKind.expense;
    final cats = _categories;
    _selectedCategory = existing != null && cats.contains(existing.category)
        ? existing.category
        : cats.first;
    _draftCurrency = existing?.currency ?? AppCurrency.tryLira;
    _selectedDate = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _setKind(TransactionKind kind) {
    if (_kind == kind) return;
    setState(() {
      _kind = kind;
      if (!_categories.contains(_selectedCategory)) {
        _selectedCategory = _categories.first;
      }
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveExpense() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final controller = Get.find<ExpenseController>();
    controller.saveExpense(
      existingId: widget.expenseToEdit?.id,
      amountText: _amountController.text,
      currency: _draftCurrency,
      category: _selectedCategory,
      date: _selectedDate,
      description: _descriptionController.text,
      kind: _kind,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final controller = Get.find<ExpenseController>();
    final isEdit = widget.expenseToEdit != null;
    final brightness = theme.brightness;
    final title = isEdit
        ? (_kind == TransactionKind.income
            ? l10n.editIncome
            : l10n.editExpense)
        : (_kind == TransactionKind.income
            ? l10n.newIncome
            : l10n.newExpense);

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(title),
      ),
      body: AnimatedMeshBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.typeLabel,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text(l10n.expense),
                              selected: _kind == TransactionKind.expense,
                              onSelected: (_) =>
                                  _setKind(TransactionKind.expense),
                            ),
                            ChoiceChip(
                              label: Text(l10n.income),
                              selected: _kind == TransactionKind.income,
                              onSelected: (_) =>
                                  _setKind(TransactionKind.income),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _amountController,
                          style: AppTypography.price(
                            fontSize: 22,
                            brightness: brightness,
                            color: colors.onSurface,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.amount,
                            hintText: '0,00',
                            prefixIcon: const Icon(Icons.payments_outlined),
                            suffixText: _draftCurrency.symbol,
                            suffixStyle: AppTypography.price(
                              fontSize: 18,
                              brightness: brightness,
                              color: colors.onSurface,
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: false,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Lütfen bir tutar girin';
                            }
                            final parsed = double.tryParse(
                              value.trim().replaceAll(',', '.'),
                            );
                            if (parsed == null) {
                              return 'Geçerli bir sayı girin';
                            }
                            if (parsed <= 0) {
                              return 'Tutar sıfır veya negatif olamaz';
                            }
                            if (parsed < 0.01) {
                              return 'Tutar en az 0,01 olmalıdır';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.currency,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppCurrency.values.map((c) {
                            final isSelected = _draftCurrency == c;
                            return ChoiceChip(
                              label: Text('${c.symbol} ${c.code}'),
                              selected: isSelected,
                              onSelected: (_) =>
                                  setState(() => _draftCurrency = c),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.category,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _categories.map((category) {
                            final selected = _selectedCategory == category;
                            return ChoiceChip(
                              label: Text(category),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = category),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: InputDecoration(
                            labelText: l10n.descriptionOptional,
                            prefixIcon: const Icon(Icons.notes_outlined),
                          ),
                          textInputAction: TextInputAction.done,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 20),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.date,
                              prefixIcon:
                                  const Icon(Icons.calendar_today_outlined),
                              suffixIcon:
                                  const Icon(Icons.edit_calendar_outlined),
                            ),
                            child: Text(
                              '${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Obx(() {
                  final saving = controller.isSaving.value;
                  return FilledButton(
                    onPressed: saving ? null : _saveExpense,
                    child: saving
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onPrimary,
                            ),
                          )
                        : Text(isEdit ? l10n.update : l10n.save),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
