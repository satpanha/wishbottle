import 'package:material_ui/material_ui.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.autofillHints,
    this.enabled = true,
    this.onSubmitted,
    this.maxLines = 1,
    this.errorText,
  });
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final bool obscureText, enabled;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final VoidCallback? onSubmitted;
  final int maxLines;
  final String? errorText;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    decoration: InputDecoration(labelText: label, errorText: errorText),
    validator: validator,
    obscureText: obscureText,
    enabled: enabled,
    maxLines: maxLines,
    keyboardType: keyboardType,
    autofillHints: autofillHints,
    autocorrect: !obscureText,
    enableSuggestions: !obscureText,
    textInputAction: onSubmitted == null ? TextInputAction.next : TextInputAction.done,
    onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
  );
}
