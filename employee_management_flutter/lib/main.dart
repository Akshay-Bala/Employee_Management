import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/router/app_route_names.dart';
import 'app/router/app_router.dart';
import 'core/config/colors.dart';
import 'features/employees/data/employee_api_service.dart';
import 'features/employees/presentation/providers/employee_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.apiService});

  final EmployeeApiService? apiService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          EmployeeProvider(apiService ?? EmployeeApiService())
            ..fetchEmployees(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Employee Directory',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          scaffoldBackgroundColor: AppColors.scaffoldBackground,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.darkBlue,
            foregroundColor: AppColors.white,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          useMaterial3: true,
        ),
        initialRoute: AppRouteNames.employees,
        routes: AppRouter.routes,
      ),
    );
  }
}
