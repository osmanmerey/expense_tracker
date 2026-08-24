import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';

class UserModel {
  final String id;
  final String email;
  String role;

  UserModel({required this.id, required this.email, required this.role});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
    );
  }

  bool get isAdmin => role.toLowerCase() == 'admin';
}

class AdminExpenseModel {
  final String title;
  final double amount;
  final String date;
  final String currency;
  final bool isIncome;

  AdminExpenseModel({
    required this.title,
    required this.amount,
    required this.date,
    required this.currency,
    required this.isIncome,
  });

  factory AdminExpenseModel.fromJson(Map<String, dynamic> json) {
    bool isIncomeCalc = false;
    if (json['kind'] != null) {
      final kindObj = json['kind'];
      if (kindObj is int && kindObj == 1) {
        isIncomeCalc = true;
      } else if (kindObj is String &&
          kindObj.toString().toLowerCase() == 'income') {
        isIncomeCalc = true;
      }
    }

    return AdminExpenseModel(
      title: json['title'] ?? 'İsimsiz İşlem',
      amount: (json['amount'] ?? 0).toDouble(),
      date: json['date'] ?? '',
      currency: json['currency'] ?? 'TRY',
      isIncome: isIncomeCalc,
    );
  }
}

class AdminController extends GetxController {
  var isLoading = false.obs;
  var usersList = <UserModel>[].obs;
  var isExpensesLoading = false.obs;
  var selectedUserExpenses = <AdminExpenseModel>[].obs;

  late final ApiClient _apiClient;

  @override
  void onInit() {
    super.onInit();
    _apiClient = Get.find<ApiClient>();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    isLoading.value = true;
    try {
      final response = await _apiClient.get('/Users');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        usersList.value = data.map((e) => UserModel.fromJson(e)).toList();
      }
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Kullanıcılar yüklenemedi',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void viewUserExpenses(UserModel user) async {
    selectedUserExpenses.clear();
    isExpensesLoading.value = true;
    _showExpensesDialog(user.email);

    try {
      final response = await _apiClient.get('/Expenses/user/${user.id}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        selectedUserExpenses.value = data
            .map((e) => AdminExpenseModel.fromJson(e))
            .toList();
      }
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Hareketler yüklenemedi',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isExpensesLoading.value = false;
    }
  }

  // --- YENİ EKLENEN UI İYİLEŞTİRMELERİ ---
  String _formatCurrency(double amount) {
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    String mathFunc(Match match) => '${match[1]}.';
    String numStr = amount.toStringAsFixed(2);
    List<String> parts = numStr.split('.');
    String result = parts[0].replaceAllMapped(reg, mathFunc);
    return '$result,${parts[1]}';
  }

  String _getCurrencySymbol(String code) {
    switch (code.toUpperCase()) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'TRY':
        return '₺';
      case 'GBP':
        return '£';
      default:
        return code;
    }
  }

  String _formatDate(String dateStr) {
    try {
      final DateTime d = DateTime.parse(dateStr);
      const months = [
        'Oca',
        'Şub',
        'Mar',
        'Nis',
        'May',
        'Haz',
        'Tem',
        'Ağu',
        'Eyl',
        'Eki',
        'Kas',
        'Ara',
      ];
      return '${d.day} ${months[d.month - 1]} ${d.year}';
    } catch (e) {
      return dateStr.split('T').first;
    }
  }

  IconData _getCategoryIcon(String title) {
    final t = title.toLowerCase();
    if (t.contains('ulaşım') || t.contains('bilet') || t.contains('benzin'))
      return Icons.directions_car;
    if (t.contains('doğalgaz') || t.contains('fatura') || t.contains('su'))
      return Icons.receipt_long;
    if (t.contains('maaş') || t.contains('gelir'))
      return Icons.account_balance_wallet;
    if (t.contains('market') || t.contains('bakkal'))
      return Icons.shopping_cart;
    if (t.contains('yemek') || t.contains('kafe') || t.contains('restoran'))
      return Icons.restaurant;
    if (t.contains('kira') || t.contains('ev')) return Icons.home;
    return Icons.category;
  }

  void _showExpensesDialog(String email) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF2A2D3E),
        title: Text(
          '$email Hesap Hareketleri',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: 450,
          height: 550,
          child: Obx(() {
            if (isExpensesLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.blueAccent),
              );
            }
            if (selectedUserExpenses.isEmpty) {
              return const Center(
                child: Text(
                  "Henüz bir kayıt yok.",
                  style: TextStyle(color: Colors.white54),
                ),
              );
            }

            // Özet Bilgileri Hesapla
            double totalIncome = selectedUserExpenses
                .where((e) => e.isIncome)
                .fold(0, (sum, e) => sum + e.amount);
            double totalExpense = selectedUserExpenses
                .where((e) => !e.isIncome)
                .fold(0, (sum, e) => sum + e.amount);
            double netBalance = totalIncome - totalExpense;
            Color balanceColor = netBalance >= 0
                ? Colors.greenAccent
                : Colors.redAccent;

            return Column(
              children: [
                // 1. ÖZET KARTI (Net Durum)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2C),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Net Durum:",
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      Text(
                        '${netBalance >= 0 ? '+' : ''}${_formatCurrency(netBalance)}',
                        style: TextStyle(
                          color: balanceColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. LİSTE
                Expanded(
                  child: ListView(
                    children: selectedUserExpenses.map((exp) {
                      final isInc = exp.isIncome;
                      final color = isInc
                          ? Colors.greenAccent
                          : Colors.redAccent;
                      final prefix = isInc ? '+' : '-';
                      final icon = _getCategoryIcon(exp.title);

                      return Card(
                        color: const Color(0xFF1E1E2C),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Colors.white12),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withOpacity(0.15),
                            child: Icon(icon, color: color, size: 20),
                          ),
                          title: Text(
                            exp.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            _formatDate(exp.date),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white54,
                            ),
                          ),
                          trailing: Text(
                            '$prefix${_formatCurrency(exp.amount)} ${_getCurrencySymbol(exp.currency)}',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            );
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Kapat',
              style: TextStyle(color: Colors.tealAccent, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> changeRole(String id, String newRole) async {
    await _apiClient.put('/Users/$id/role', {'role': newRole});
    fetchUsers();
  }

  Future<void> deleteUser(String id) async {
    await _apiClient.delete('/Users/$id');
    fetchUsers();
  }
}
