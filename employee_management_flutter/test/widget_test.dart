import 'dart:async';
import 'dart:convert';

import 'package:employee_management_flutter/main.dart';
import 'package:employee_management_flutter/features/employees/data/employee_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('loads employees and highlights only server-qualified records', (
    tester,
  ) async {
    await pumpDirectory(tester, (request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/employees');
      expect(request.headers['Accept'], 'application/json');
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Employees retrieved successfully.',
          'total': 3,
          'data': [
            employeeJson(
              id: 1,
              name: 'Avery Active',
              status: 'active',
              isHighlighted: true,
            ),
            employeeJson(
              id: 2,
              name: 'Inactive Employee',
              status: 'inactive',
              isHighlighted: false,
            ),
            employeeJson(
              id: 3,
              name: 'New Active Employee',
              status: 'active',
              isHighlighted: false,
            ),
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    expect(find.text('Avery Active'), findsOneWidget);
    expect(find.text('Inactive Employee'), findsOneWidget);
    expect(find.text('New Active Employee'), findsOneWidget);
    expect(find.text('3 employees'), findsOneWidget);
    expect(find.text('Active · More than 5 years of service'), findsOneWidget);
    expect(
      tester.widget<Card>(find.byKey(const ValueKey('employee-1'))).color,
      const Color(0xFFEAF6EC),
    );
    expect(
      tester.widget<Card>(find.byKey(const ValueKey('employee-2'))).color,
      Colors.white,
    );
    expect(
      tester.widget<Card>(find.byKey(const ValueKey('employee-3'))).color,
      Colors.white,
    );
  });

  testWidgets('shows an empty state when there are no employees', (
    tester,
  ) async {
    await pumpDirectory(tester, (_) async {
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Employees retrieved successfully.',
          'total': 0,
          'data': [],
        }),
        200,
      );
    });

    expect(find.text('No employees yet'), findsOneWidget);
    expect(find.text('0 employees'), findsOneWidget);
  });

  testWidgets('shows the request error and retry action', (tester) async {
    await pumpDirectory(tester, (_) async => http.Response('Unavailable', 503));

    expect(find.text('Could not load employees'), findsOneWidget);
    expect(find.text('Unable to load employees (HTTP 503).'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('shows a loading state while the request is pending', (
    tester,
  ) async {
    final response = Completer<http.Response>();
    final service = EmployeeApiService(
      client: MockClient((_) => response.future),
      baseUrl: 'http://example.test/api/',
    );

    await tester.pumpWidget(MyApp(apiService: service));
    await tester.pump();

    expect(find.text('Loading employees...'), findsOneWidget);

    response.complete(
      http.Response(
        jsonEncode({
          'success': true,
          'message': 'Employees retrieved successfully.',
          'total': 0,
          'data': [],
        }),
        200,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No employees yet'), findsOneWidget);
  });

  testWidgets('creates an employee and updates the directory', (tester) async {
    final service = EmployeeApiService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return employeeListResponse([]);
        }

        expect(request.method, 'POST');
        expect(request.url.path, '/api/employees');
        expect(request.headers['Content-Type'], 'application/json');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body.containsKey('employee_code'), isFalse);
        expect(body['name'], 'Morgan Lee');
        expect(body['email'], 'morgan@example.com');
        expect(body['phone'], '5550100123');
        expect(body['department'], 'Engineering');
        expect(body['designation'], 'Developer');
        expect(body['status'], 'active');
        expect(
          body['date_of_joining'],
          matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')),
        );

        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Employee created successfully.',
            'data': employeeJson(
              id: 201,
              name: 'Morgan Lee',
              status: 'active',
              isHighlighted: false,
              employeeCode: 'EMP001',
              email: 'morgan@example.com',
              phone: '5550100123',
            ),
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      }),
      baseUrl: 'http://example.test/api/',
    );

    await tester.pumpWidget(MyApp(apiService: service));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('addEmployee')));
    await tester.pumpAndSettle();
    await fillEmployeeForm(tester);
    final phoneField = find.byKey(const ValueKey('phoneField'));
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '5550100123');
    await tester.ensureVisible(find.byKey(const ValueKey('saveEmployee')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('saveEmployee')));
    await tester.pumpAndSettle();

    expect(find.text('Morgan Lee'), findsOneWidget);
    expect(find.text('1 employee'), findsOneWidget);
    expect(find.text('EMP001'), findsOneWidget);
    expect(find.text('Morgan Lee was added successfully.'), findsOneWidget);
  });

  testWidgets('shows server validation errors on the add form', (tester) async {
    final service = EmployeeApiService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return employeeListResponse([]);
        }
        return http.Response(
          jsonEncode({
            'message': 'The given data was invalid.',
            'errors': {
              'employee_code': ['The employee code has already been taken.'],
              'email': ['The email has already been taken.'],
            },
          }),
          422,
          headers: {'content-type': 'application/json'},
        );
      }),
      baseUrl: 'http://example.test/api/',
    );

    await tester.pumpWidget(MyApp(apiService: service));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('addEmployee')));
    await tester.pumpAndSettle();
    await fillEmployeeForm(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('saveEmployee')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('saveEmployee')));
    await tester.pumpAndSettle();

    expect(find.text('The given data was invalid.'), findsOneWidget);
    expect(
      find.text('The employee code has already been taken.'),
      findsOneWidget,
    );
    expect(find.text('The email has already been taken.'), findsWidgets);
  });

  testWidgets('validates a provided phone number has exactly 10 digits', (
    tester,
  ) async {
    var postCount = 0;
    final service = EmployeeApiService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return employeeListResponse([]);
        }
        postCount++;
        return http.Response('Unexpected request', 500);
      }),
      baseUrl: 'http://example.test/api/',
    );

    await tester.pumpWidget(MyApp(apiService: service));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('addEmployee')));
    await tester.pumpAndSettle();
    await fillEmployeeForm(tester);
    final phoneField = find.byKey(const ValueKey('phoneField'));
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '123456789');
    await tester.ensureVisible(find.byKey(const ValueKey('saveEmployee')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('saveEmployee')));
    await tester.pumpAndSettle();

    expect(
      find.text('Phone number must be exactly 10 digits.'),
      findsOneWidget,
    );
    expect(postCount, 0);
  });
}

Future<void> fillEmployeeForm(WidgetTester tester) async {
  const values = {
    'nameField': 'Morgan Lee',
    'emailField': 'morgan@example.com',
    'departmentField': 'Engineering',
    'designationField': 'Developer',
  };
  for (final entry in values.entries) {
    final field = find.byKey(ValueKey(entry.key));
    await tester.ensureVisible(field);
    await tester.enterText(field, entry.value);
  }
}

Future<void> pumpDirectory(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) handler,
) async {
  final service = EmployeeApiService(
    client: MockClient(handler),
    baseUrl: 'http://example.test/api/',
  );
  await tester.pumpWidget(MyApp(apiService: service));
  await tester.pumpAndSettle();
}

http.Response employeeListResponse(List<Map<String, dynamic>> employees) {
  return http.Response(
    jsonEncode({
      'success': true,
      'message': 'Employees retrieved successfully.',
      'total': employees.length,
      'data': employees,
    }),
    200,
    headers: {'content-type': 'application/json'},
  );
}

Map<String, dynamic> employeeJson({
  required int id,
  required String name,
  required String status,
  required bool isHighlighted,
  String? employeeCode,
  String? email,
  String? phone,
}) {
  return {
    'id': id,
    'employee_code': employeeCode ?? 'EMP$id',
    'name': name,
    'email': email ?? '$name@example.com',
    'phone': phone,
    'department': 'Engineering',
    'designation': 'Developer',
    'date_of_joining': '2019-01-10',
    'status': status,
    'is_highlighted': isHighlighted,
  };
}
