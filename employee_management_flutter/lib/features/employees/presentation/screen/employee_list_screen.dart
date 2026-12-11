import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/app_route_names.dart';
import '../../../../core/config/colors.dart';
import '../../../../core/widgets/app_feedback_panel.dart';
import '../../domain/employee.dart';
import '../providers/employee_provider.dart';
import '../widgets/employee_card.dart';

class EmployeeListScreen extends StatelessWidget {
  const EmployeeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeProvider>(
      builder: (context, employees, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Employee Directory'),
            actions: [
              IconButton(
                key: const ValueKey('refreshEmployees'),
                tooltip: 'Refresh employees',
                onPressed: employees.isLoading
                    ? null
                    : employees.fetchEmployees,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('addEmployee'),
            onPressed: () async {
              final result = await Navigator.of(
                context,
              ).pushNamed<Object?>(AppRouteNames.addEmployee);
              if (context.mounted && result is Employee) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${result.name} was added successfully.'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add employee'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DirectoryHeader(count: employees.employees.length),
                      const SizedBox(height: 20),
                      Expanded(child: _content(employees)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _content(EmployeeProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 14),
            Text('Loading employees...'),
          ],
        ),
      );
    }

    if (provider.error != null) {
      return Center(
        child: AppFeedbackPanel(
          icon: Icons.cloud_off_outlined,
          title: 'Could not load employees',
          message: provider.error.toString(),
          action: FilledButton.icon(
            onPressed: provider.fetchEmployees,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ),
      );
    }

    if (provider.employees.isEmpty) {
      return const Center(
        child: AppFeedbackPanel(
          icon: Icons.people_outline,
          title: 'No employees yet',
          message: 'Employee records will appear here when available.',
        ),
      );
    }

    return ListView.separated(
      key: const ValueKey('employeeList'),
      itemCount: provider.employees.length,
      padding: const EdgeInsets.only(bottom: 12),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return EmployeeCard(employee: provider.employees[index]);
      },
    );
  }
}

class _DirectoryHeader extends StatelessWidget {
  const _DirectoryHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Team directory',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkBlue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Browse employee details and current status.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count ${count == 1 ? 'employee' : 'employees'}',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
