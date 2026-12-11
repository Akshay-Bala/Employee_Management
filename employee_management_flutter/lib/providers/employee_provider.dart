import 'package:employee_management_flutter/features/employees/data/employee_api_service.dart';
import 'package:employee_management_flutter/features/employees/domain/employee.dart';
import 'package:flutter/foundation.dart';



class EmployeeProvider extends ChangeNotifier {
  EmployeeProvider(this._apiService);

  final EmployeeApiService _apiService;
  List<Employee> _employees = [];
  Object? _error;
  Object? _saveError;
  bool _isLoading = false;
  bool _isSaving = false;

  List<Employee> get employees => List.unmodifiable(_employees);
  Object? get error => _error;
  Object? get saveError => _saveError;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  Future<void> fetchEmployees() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _employees = await _apiService.getEmployees();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Employee?> addEmployee(Map<String, Object?> employeeData) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners();

    try {
      final employee = await _apiService.createEmployee(employeeData);
      _employees = [..._employees, employee];
      _error = null;
      return employee;
    } catch (error) {
      _saveError = error;
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _apiService.close();
    super.dispose();
  }
}
