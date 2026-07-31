import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/currency/app_currency.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/animated_mesh_background.dart';
import '../../domain/entities/expense.dart';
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

  final List<String> _categories = [
    'Yemek',
    'Ulaşım',
    'Fatura',
    'Market',
    'Diğer',
  ];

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
    _selectedCategory = existing?.category ?? _categories.first;
    _draftCurrency = existing?.currency ?? AppCurrency.tryLira;
    _selectedDate = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = Get.find<ExpenseController>();
    final isEdit = widget.expenseToEdit != null;
    final brightness = theme.brightness;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(isEdit ? 'Harcamayı Düzenle' : 'Yeni Harcama'),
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
                        TextFormField(
                          controller: _amountController,
                          style: AppTypography.price(
                            fontSize: 22,
                            brightness: brightness,
                            color: colors.onSurface,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Tutar',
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
                          'Para birimi',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isEdit
                              ? 'Değişiklik yalnızca bu kayıt için geçerlidir.'
                              : 'Bu para birimi yalnızca bu kayıtta saklanır.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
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
                          'Kategori',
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
                          decoration: const InputDecoration(
                            labelText: 'Açıklama (opsiyonel)',
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                          textInputAction: TextInputAction.done,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 20),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Tarih',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                              suffixIcon: Icon(Icons.edit_calendar_outlined),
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
                        : Text(isEdit ? 'Güncelle' : 'Kaydet'),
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
