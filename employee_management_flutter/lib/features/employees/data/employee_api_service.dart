import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../domain/employee.dart';

class EmployeeApiService {
  EmployeeApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? _configuredBaseUrl;

  static const _configuredBaseUrl = String.fromEnvironment(
    'EMPLOYEE_API_BASE_URL',
  );

  final http.Client _client;
  final String _baseUrl;

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/';
    }
    return 'http://127.0.0.1:8000/api/';
  }

  Uri get _employeesUri {
    final baseUrl = _baseUrl.isEmpty ? _defaultBaseUrl : _baseUrl;
    return Uri.parse(
      baseUrl.endsWith('/') ? '${baseUrl}employees' : '$baseUrl/employees',
    );
  }

  Future<List<Employee>> getEmployees() async {
    final response = await _client.get(
      _employeesUri,
      headers: const {'Accept': 'application/json'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw EmployeeApiException(
        'Unable to load employees (HTTP ${response.statusCode}).',
      );
    }

    final decoded = _decodeObject(response.body);
    if (decoded['success'] != true) {
      throw EmployeeApiException(
        decoded['message'] as String? ?? 'The employee API request failed.',
      );
    }

    final data = decoded['data'];
    if (data is! List) {
      throw const FormatException(
        'The employee API response did not contain an employee list.',
      );
    }

    return data.map(_parseEmployee).toList();
  }

  Future<Employee> createEmployee(Map<String, Object?> employee) async {
    final response = await _client.post(
      _employeesUri,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(employee),
    );

    if (response.statusCode == 422) {
      final decoded = _decodeObject(response.body);
      throw EmployeeApiException(
        decoded['message'] as String? ?? 'Please check the employee details.',
        fieldErrors: _parseValidationErrors(decoded['errors']),
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw EmployeeApiException(
        'Unable to add employee (HTTP ${response.statusCode}).',
      );
    }

    final decoded = _decodeObject(response.body);
    if (decoded['success'] != true) {
      throw EmployeeApiException(
        decoded['message'] as String? ?? 'The employee could not be added.',
      );
    }
    return _parseEmployee(decoded['data']);
  }

  Map<String, dynamic> _decodeObject(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('The employee API returned an invalid response.');
    }
    return decoded;
  }

  Employee _parseEmployee(Object? record) {
    if (record is! Map<String, dynamic>) {
      throw const FormatException(
        'The employee API returned an invalid employee record.',
      );
    }
    return Employee.fromJson(record);
  }

  Map<String, List<String>> _parseValidationErrors(Object? errors) {
    if (errors is! Map) {
      return const {};
    }

    final fieldErrors = <String, List<String>>{};
    for (final entry in errors.entries) {
      if (entry.key is String && entry.value is List) {
        fieldErrors[entry.key as String] = (entry.value as List)
            .map((message) => message.toString())
            .toList();
      }
    }
    return fieldErrors;
  }

  void close() {
    _client.close();
  }
}

class EmployeeApiException implements Exception {
  const EmployeeApiException(this.message, {this.fieldErrors = const {}});

  final String message;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => message;
}
