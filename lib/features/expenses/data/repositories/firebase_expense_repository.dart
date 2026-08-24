import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_load_result.dart';
import '../../domain/repositories/i_expense_repository.dart';
import '../models/expense_dto.dart';

class FirebaseExpenseRepository implements IExpenseRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _boxName = 'expensesCacheBox';

  @override
  Future<ExpenseLoadResult> getExpenses(String userId) async {
    final box = await Hive.openBox(_boxName);
    final cacheKey = 'cached_expenses_$userId';

    try {
      final snapshot = await _firestore
          .collection('expenses')
          .where('userId', isEqualTo: userId)
          .get();

      final expenses = snapshot.docs.map((doc) {
        final dto = ExpenseDto.fromMap(doc.id, doc.data());
        return dto.toEntity();
      }).toList();

      final cacheData = expenses.map((e) {
        final dto = ExpenseDto.fromEntity(e);
        var map = dto.toMap();
        map['id'] = dto.id;
        return map;
      }).toList();

      await box.put(cacheKey, cacheData);

      return ExpenseLoadResult(expenses: expenses);
    } catch (e) {
      final cachedData = box.get(cacheKey);

      if (cachedData != null) {
        final List<dynamic> rawList = cachedData;
        final cached = rawList.map((data) {
          final dto =
              ExpenseDto.fromMap(data['id'], Map<String, dynamic>.from(data));
          return dto.toEntity();
        }).toList();
        return ExpenseLoadResult(expenses: cached, isStale: true);
      }
      return const ExpenseLoadResult(expenses: []);
    }
  }

  @override
  Future<void> addExpense(Expense expense) async {
    final dto = ExpenseDto.fromEntity(expense);
    await _firestore.collection('expenses').add(dto.toMap());
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final dto = ExpenseDto.fromEntity(expense);
    await _firestore.collection('expenses').doc(dto.id).update(dto.toMap());
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _firestore.collection('expenses').doc(id).delete();
  }
}
