import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/auth_validation.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_text_field.dart';

class AuthFields extends StatelessWidget {
  const AuthFields({
    super.key,
    required this.isRegister,
    required this.isLoading,
    required this.email,
    required this.password,
    required this.name,
    required this.onSubmitted,
  });

  final bool isRegister;
  final bool isLoading;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController name;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (isRegister) ...[_name, const SizedBox(height: AppSpacing.s16)],
      AppTextField(
        controller: email,
        label: 'Email',
        hintText: 'you@example.com',
        validator: validateEmail,
        keyboardType: TextInputType.emailAddress,
        enabled: !isLoading,
        autofillHints: const [AutofillHints.email],
      ),
      const SizedBox(height: AppSpacing.s16),
      _passwordField,
      const SizedBox(height: AppSpacing.s24),
    ],
  );

  Widget get _name => AppTextField(
    controller: name,
    label: 'Name',
    hintText: 'Your name',
    validator: validateName,
    autofillHints: const [AutofillHints.name],
    enabled: !isLoading,
  );

  Widget get _passwordField => AppTextField(
    controller: password,
    label: 'Password',
    hintText: isRegister ? 'At least 8 characters' : null,
    validator: isRegister ? validatePassword : validateLoginPassword,
    obscureText: true,
    enabled: !isLoading,
    onSubmitted: onSubmitted,
    autofillHints: [
      isRegister ? AutofillHints.newPassword : AutofillHints.password,
    ],
  );
}
