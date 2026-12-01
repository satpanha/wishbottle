import 'package:material_ui/material_ui.dart';

import '../widgets/auth_form.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});
  @override
  Widget build(BuildContext context) => const AuthForm(isRegister: false);
}
