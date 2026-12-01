import 'package:material_ui/material_ui.dart';

import '../widgets/auth_form.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});
  @override
  Widget build(BuildContext context) => const AuthForm(isRegister: true);
}
