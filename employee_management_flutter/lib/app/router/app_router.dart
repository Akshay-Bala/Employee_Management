import 'package:flutter/material.dart';

import '../../features/add_employees/presentation/screens/add_employee_screen.dart';
import '../../features/employees/presentation/screen/employee_list_screen.dart';
import 'app_route_names.dart';

class AppRouter {
  const AppRouter._();

  static Map<String, WidgetBuilder> get routes => {
    AppRouteNames.employees: (_) => const EmployeeListScreen(),
    AppRouteNames.addEmployee: (_) => const AddEmployeeScreen(),
  };
}
