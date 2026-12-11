import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/config/colors.dart';
import '../../../employees/data/employee_api_service.dart';
import '../../../employees/presentation/providers/employee_provider.dart';
import '../widgets/employee_form_field.dart';

class AddEmployeeScreen extends StatefulWidget {
  const AddEmployeeScreen({super.key});

  @override
  State<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends State<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  final _designationController = TextEditingController();
  late final _joiningDateController = TextEditingController(
    text: _formatDate(_dateOfJoining),
  );
  final Map<String, List<String>> _serverErrors = {};

  late DateTime _dateOfJoining = _today;
  String _status = 'active';
  String? _submissionError;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    _designationController.dispose();
    _joiningDateController.dispose();
    super.dispose();
  }

  Future<void> _selectJoiningDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateOfJoining,
      firstDate: DateTime(1900),
      lastDate: _today,
      helpText: 'Select date of joining',
    );
    if (selectedDate != null && mounted) {
      setState(() {
        _dateOfJoining = selectedDate;
        _joiningDateController.text = _formatDate(selectedDate);
        _serverErrors.remove('date_of_joining');
        _submissionError = null;
      });
    }
  }

  Future<void> _save(EmployeeProvider provider) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final employee = await provider.addEmployee({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      'department': _departmentController.text.trim(),
      'designation': _designationController.text.trim(),
      'date_of_joining': _formatDate(_dateOfJoining),
      'status': _status,
    });

    if (!mounted) {
      return;
    }
    if (employee != null) {
      Navigator.of(context).pop(employee);
      return;
    }

    final error = provider.saveError;
    setState(() {
      if (error is EmployeeApiException) {
        _serverErrors
          ..clear()
          ..addAll(error.fieldErrors);
        _submissionError = error.message;
      } else {
        _submissionError = error?.toString() ?? 'Unable to add employee.';
      }
    });
    _formKey.currentState?.validate();
  }

  void _clearServerError(String field) {
    if (_serverErrors.containsKey(field) || _submissionError != null) {
      setState(() {
        _serverErrors.remove(field);
        _submissionError = null;
      });
    }
  }

  String? _serverError(String field) {
    final errors = _serverErrors[field];
    return errors == null || errors.isEmpty ? null : errors.first;
  }

  String? _validateField(
    String field,
    String label,
    String? value, {
    bool required = true,
    String? Function(String?)? extraValidator,
  }) {
    final serverError = _serverError(field);
    if (serverError != null) {
      return serverError;
    }
    if (required && (value == null || value.trim().isEmpty)) {
      return '$label is required.';
    }
    return extraValidator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Add employee')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'Employee details',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.darkBlue,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Complete the fields below to add a record to the directory.',
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                      const SizedBox(height: 22),
                      EmployeeFormField(
                        field: 'name',
                        label: 'Full name',
                        controller: _nameController,
                        maxLength: 150,
                        isSaving: provider.isSaving,
                        validator: (value) =>
                            _validateField('name', 'Full name', value),
                        onChanged: (_) => _clearServerError('name'),
                      ),
                      const SizedBox(height: 14),
                      EmployeeFormField(
                        field: 'email',
                        label: 'Email',
                        controller: _emailController,
                        maxLength: 255,
                        isSaving: provider.isSaving,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) => _validateField(
                          'email',
                          'Email',
                          value,
                          extraValidator: (value) {
                            if (value != null &&
                                !RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(value.trim())) {
                              return 'Enter a valid email address.';
                            }
                            return null;
                          },
                        ),
                        onChanged: (_) => _clearServerError('email'),
                      ),
                      const SizedBox(height: 14),
                      EmployeeFormField(
                        field: 'phone',
                        label: 'Phone (optional)',
                        controller: _phoneController,
                        maxLength: 10,
                        isSaving: provider.isSaving,
                        required: false,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) => _validateField(
                          'phone',
                          'Phone number',
                          value,
                          required: false,
                          extraValidator: (value) {
                            if (value != null &&
                                value.isNotEmpty &&
                                value.length != 10) {
                              return 'Phone number must be exactly 10 digits.';
                            }
                            return null;
                          },
                        ),
                        onChanged: (_) => _clearServerError('phone'),
                      ),
                      const SizedBox(height: 14),
                      EmployeeFormField(
                        field: 'department',
                        label: 'Department',
                        controller: _departmentController,
                        maxLength: 100,
                        isSaving: provider.isSaving,
                        validator: (value) =>
                            _validateField('department', 'Department', value),
                        onChanged: (_) => _clearServerError('department'),
                      ),
                      const SizedBox(height: 14),
                      EmployeeFormField(
                        field: 'designation',
                        label: 'Designation',
                        controller: _designationController,
                        maxLength: 100,
                        isSaving: provider.isSaving,
                        validator: (value) =>
                            _validateField('designation', 'Designation', value),
                        onChanged: (_) => _clearServerError('designation'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const ValueKey('date_of_joiningField'),
                        readOnly: true,
                        enabled: !provider.isSaving,
                        decoration: const InputDecoration(
                          labelText: 'Date of joining *',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_month_outlined),
                        ),
                        controller: _joiningDateController,
                        onTap: _selectJoiningDate,
                        validator: (_) =>
                            _serverError('date_of_joining') ??
                            (_dateOfJoining.isAfter(_today)
                                ? 'Date of joining cannot be in the future.'
                                : null),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        key: const ValueKey('statusField'),
                        initialValue: _status,
                        decoration: const InputDecoration(
                          labelText: 'Employment status *',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'active',
                            child: Text('Active'),
                          ),
                          DropdownMenuItem(
                            value: 'inactive',
                            child: Text('Inactive'),
                          ),
                        ],
                        validator: (_) => _serverError('status'),
                        onChanged: provider.isSaving
                            ? null
                            : (status) {
                                if (status != null) {
                                  setState(() {
                                    _status = status;
                                    _serverErrors.remove('status');
                                    _submissionError = null;
                                  });
                                }
                              },
                      ),
                      if (_submissionError != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _submissionError!,
                          key: const ValueKey('employeeSaveError'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      for (final error in _serverErrors.values.expand(
                        (errors) => errors,
                      ))
                        Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        key: const ValueKey('saveEmployee'),
                        onPressed: provider.isSaving
                            ? null
                            : () => _save(provider),
                        icon: provider.isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.person_add_alt_1),
                        label: Text(
                          provider.isSaving
                              ? 'Saving employee...'
                              : 'Save employee',
                        ),
                      ),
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

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
