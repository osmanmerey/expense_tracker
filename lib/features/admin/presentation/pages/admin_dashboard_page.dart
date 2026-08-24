import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/admin_controller.dart'; // Yolu projene göre kontrol etmeyi unutma!

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AdminController controller = Get.put(AdminController());

    return Scaffold(
      body: Row(
        children: [
          // SOL MENÜ
          Container(
            width: 250,
            color: const Color(0xFF1E1E2C),
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.blueAccent,
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Expense Tracker',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Yönetim Paneli',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(height: 40),
                const Divider(color: Colors.white24, thickness: 1),

                ListTile(
                  leading: const Icon(Icons.arrow_back, color: Colors.white70),
                  title: const Text(
                    'Ana Sayfaya Dön',
                    style: TextStyle(color: Colors.white70),
                  ),
                  onTap: () => Get.back(),
                ),
                ListTile(
                  leading: const Icon(Icons.security, color: Colors.blueAccent),
                  title: const Text(
                    'Kullanıcı Yönetimi',
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  tileColor: Colors.white.withOpacity(0.05),
                  onTap: () {},
                ),
              ],
            ),
          ),

          // SAĞ İÇERİK (TABLO)
          Expanded(
            child: Container(
              color: Colors.grey[100],
              padding: const EdgeInsets.all(40.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sisteme Kayıtlı Kullanıcılar',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E1E2C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kullanıcı rollerini güncelleyebilir veya hesapları sistemden silebilirsiniz.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 32),

                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.blueAccent,
                          ),
                        );
                      }

                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: double.infinity,
                            child: SingleChildScrollView(
                              child: DataTable(
                                headingRowColor: MaterialStateProperty.all(
                                  Colors.grey[200],
                                ),
                                dataRowHeight: 70,
                                columns: const [
                                  DataColumn(
                                    label: Text(
                                      'Kullanıcı Email',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Mevcut Rol',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'İşlemler',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                                rows: controller.usersList.map((user) {
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Text(
                                          user.email,
                                          style: const TextStyle(fontSize: 15),
                                        ),
                                      ),
                                      DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: user.isAdmin
                                                ? Colors.purple.withOpacity(0.1)
                                                : Colors.blue.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            user.role.toUpperCase(),
                                            style: TextStyle(
                                              color: user.isAdmin
                                                  ? Colors.purple
                                                  : Colors.blue,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // YENİ EKLENEN İNCELE BUTONU (GÖZ İKONU)
                                            Tooltip(
                                              message: 'Harcamaları İncele',
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.visibility,
                                                  color: Colors.teal,
                                                ),
                                                onPressed: () => controller
                                                    .viewUserExpenses(user),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Tooltip(
                                              message: 'Rolü Değiştir',
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.manage_accounts,
                                                  color: Colors.blueGrey,
                                                ),
                                                onPressed: () {
                                                  String newRole = user.isAdmin
                                                      ? 'user'
                                                      : 'admin';
                                                  controller.changeRole(
                                                    user.id,
                                                    newRole,
                                                  );
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Tooltip(
                                              message: 'Kullanıcıyı Sil',
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.delete_forever,
                                                  color: Colors.redAccent,
                                                ),
                                                onPressed: () => controller
                                                    .deleteUser(user.id),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
