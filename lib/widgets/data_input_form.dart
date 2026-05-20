import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class DataInputForm extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? helperText;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  const DataInputForm({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.helperText,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.primary),
        helperText: helperText,
      ),
      validator: validator,
    );
  }
}