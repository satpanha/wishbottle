import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/auth_validation.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../auth_state.dart';

class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({super.key, required this.isRegister});
  final bool isRegister;

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: formWidth),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _contents(auth),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _contents(AuthState auth) => [
    _brandMark,
    const SizedBox(height: 22),
    Text(
      widget.isRegister ? 'Start with one small step' : 'Welcome back',
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w900,
      ),
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 8),
    const Text(
      'Wish Bottle · One small step at a time.',
      textAlign: TextAlign.center,
      style: TextStyle(color: WishBottleColors.muted, fontWeight: FontWeight.w700),
    ),
    const SizedBox(height: 30),
    ..._fields(auth.isLoading),
    if (auth.error != null) _error(auth.error!),
    PrimaryButton(
      label: widget.isRegister ? 'Create account' : 'Log in',
      isLoading: auth.isLoading,
      onPressed: _submit,
    ),
    const SizedBox(height: 12),
    _switchForm(auth.isLoading),
  ];

  Widget get _brandMark => Center(
    child: Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: WishBottleColors.lavender,
        borderRadius: BorderRadius.circular(26),
      ),
      child: const Icon(
        Icons.water_drop_rounded,
        color: WishBottleColors.purple,
        size: 52,
      ),
    ),
  );

  List<Widget> _fields(bool busy) => [
    if (widget.isRegister) ...[_nameField(busy), const SizedBox(height: 16)],
    AppTextField(
      controller: _email,
      label: 'Email',
      validator: validateEmail,
      keyboardType: TextInputType.emailAddress,
      enabled: !busy,
      autofillHints: const [AutofillHints.email],
    ),
    const SizedBox(height: 16),
    AppTextField(
      controller: _password,
      label: 'Password',
      validator: widget.isRegister ? validatePassword : validateLoginPassword,
      obscureText: true,
      enabled: !busy,
      onSubmitted: _submit,
      autofillHints: [widget.isRegister ? AutofillHints.newPassword : AutofillHints.password],
    ),
    const SizedBox(height: 24),
  ];

  Widget _error(String message) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Semantics(
      liveRegion: true,
      child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ),
  );

  Widget _switchForm(bool busy) => OutlinedButton(
    onPressed: busy ? null : () => context.go(widget.isRegister ? '/login' : '/register'),
    child: Text(widget.isRegister ? 'I already have an account' : 'Create an account'),
  );

  Widget _nameField(bool busy) => AppTextField(
    controller: _name,
    label: 'Name',
    validator: validateName,
    autofillHints: const [AutofillHints.name],
    enabled: !busy,
  );

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final viewModel = ref.read(authViewModelProvider);
    if (widget.isRegister) {
      viewModel.register(_email.text, _password.text, _name.text);
      return;
    }
    viewModel.login(_email.text, _password.text);
  }
}
