import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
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
  final String? hintText;
  final String? Function(String?)? validator;
  final bool obscureText, enabled;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final VoidCallback? onSubmitted;
  final int maxLines;
  final String? errorText;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_label, _input],
    ),
  );

  Widget get _input => TextFormField(
    controller: controller,
    decoration: InputDecoration(hintText: hintText, errorText: errorText),
    validator: validator,
    obscureText: obscureText,
    enabled: enabled,
    maxLines: maxLines,
    keyboardType: keyboardType,
    autofillHints: autofillHints,
    autocorrect: !obscureText,
    enableSuggestions: !obscureText,
    textInputAction: onSubmitted == null
        ? TextInputAction.next
        : TextInputAction.done,
    onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
  );

  Widget get _label => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.s4, bottom: AppSpacing.s6),
    child: ExcludeSemantics(
      child: Text(label.toUpperCase(), style: AppTextStyles.label),
    ),
  );
}
