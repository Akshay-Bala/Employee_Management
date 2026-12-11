import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EmployeeFormField extends StatelessWidget {
  const EmployeeFormField({
    super.key,
    required this.field,
    required this.label,
    required this.controller,
    required this.maxLength,
    required this.isSaving,
    required this.validator,
    this.required = true,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
  });

  final String field;
  final String label;
  final TextEditingController controller;
  final int maxLength;
  final bool isSaving;
  final bool required;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String> validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: ValueKey('${field}Field'),
      controller: controller,
      enabled: !isSaving,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textCapitalization: field == 'email'
          ? TextCapitalization.none
          : TextCapitalization.words,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        border: const OutlineInputBorder(),
        counterText: '',
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }
}
