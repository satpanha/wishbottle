import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/widgets/primary_button.dart';
import '../auth_state.dart';
import 'auth_fields.dart';
import 'auth_header.dart';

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
        child: LayoutBuilder(
          builder: (context, constraints) => _layout(constraints, auth),
        ),
      ),
    );
  }

  Widget _layout(BoxConstraints constraints, AuthState auth) => AutofillGroup(
    child: Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: _padding(constraints),
        child: ConstrainedBox(
          constraints: _minimumSize(constraints),
          child: _frame(auth),
        ),
      ),
    ),
  );

  EdgeInsets _padding(BoxConstraints constraints) {
    final compact = constraints.maxHeight < 700;
    return EdgeInsets.fromLTRB(
      AppSpacing.s24,
      compact ? AppSpacing.s16 : AppSpacing.s48,
      AppSpacing.s24,
      compact ? AppSpacing.s16 : AppSpacing.s36,
    );
  }

  BoxConstraints _minimumSize(BoxConstraints constraints) {
    final compact = constraints.maxHeight < 700;
    final verticalPadding = compact
        ? AppSpacing.s16 + AppSpacing.s16
        : AppSpacing.s48 + AppSpacing.s36;
    return BoxConstraints(minHeight: constraints.maxHeight - verticalPadding);
  }

  Widget _frame(AuthState auth) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: formWidth),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_content(auth), _actions(auth)],
      ),
    ),
  );

  Widget _content(AuthState auth) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: formWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AuthHeader(isRegister: widget.isRegister, compact: _compact),
          SizedBox(height: _compact ? AppSpacing.s16 : AppSpacing.s24),
          AuthFields(
            isRegister: widget.isRegister,
            isLoading: auth.isLoading,
            email: _email,
            password: _password,
            name: _name,
            onSubmitted: _submit,
          ),
          if (auth.error != null) _error(auth.error!),
        ],
      ),
    ),
  );

  Widget _actions(AuthState auth) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      PrimaryButton(
        label: widget.isRegister ? 'Create account' : 'Log in',
        isLoading: auth.isLoading,
        onPressed: _submit,
      ),
      const SizedBox(height: AppSpacing.s14),
      _switchForm(auth.isLoading),
    ],
  );

  bool get _compact => MediaQuery.sizeOf(context).height < 700;

  Widget _error(String message) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s16),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );

  Widget _switchForm(bool busy) => OutlinedButton(
    onPressed: busy
        ? null
        : () => context.go(widget.isRegister ? '/login' : '/register'),
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primaryDark,
      minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
      textStyle: AppTextStyles.link,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: AppBorder.side,
      ),
    ),
    child: Text(
      widget.isRegister
          ? 'I already have an account'
          : 'New here? Create an account',
      textAlign: TextAlign.center,
    ),
  );

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final viewModel = ref.read(authViewModelProvider);
    if (widget.isRegister) {
      viewModel.register(_email.text, _password.text, _name.text);
    } else {
      viewModel.login(_email.text, _password.text);
    }
  }
}
