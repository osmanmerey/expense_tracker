// lib/main.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/network/api_client.dart';
import 'core/settings/app_settings_controller.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';

import 'features/auth/data/repositories/api_auth_repository.dart';
import 'features/auth/domain/repositories/i_auth_repository.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/auth/presentation/pages/auth_page.dart';

import 'features/expenses/data/repositories/api_expense_repository.dart';
import 'features/expenses/domain/repositories/i_expense_repository.dart';
import 'features/expenses/presentation/controllers/expense_controller.dart';
import 'features/expenses/presentation/pages/expenses_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final settings = AppSettingsController();
  await settings.init();
  Get.put<AppSettingsController>(settings);

  final tokenStorage = TokenStorage();
  await tokenStorage.init();
  Get.put<TokenStorage>(tokenStorage);
  Get.put<ApiClient>(ApiClient(tokenStorage));

  Get.put<IAuthRepository>(
    ApiAuthRepository(Get.find<ApiClient>(), Get.find<TokenStorage>()),
  );
  Get.put(AuthController(Get.find<IAuthRepository>()));

  Get.put<IExpenseRepository>(ApiExpenseRepository(Get.find<ApiClient>()));
  Get.put(ExpenseController(
    Get.find<IExpenseRepository>(),
    Get.find<IAuthRepository>(),
  ));

  final authRepo = Get.find<IAuthRepository>();
  final currentUserId = authRepo.getCurrentUserId();
  final Widget initialRoute =
      currentUserId != null ? const ExpensesPage() : const AuthPage();

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final Widget initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<AppSettingsController>();

    return Obx(
      () => GetMaterialApp(
        title: 'Expense Tracker',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: settings.themeMode.value,
        home: initialRoute,
      ),
    );
  }
}
