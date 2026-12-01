import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_state.dart';
import '../../features/auth/presentation/views/login_view.dart';
import '../../features/auth/presentation/views/register_view.dart';
import '../../features/auth/presentation/views/session_view.dart';
import '../di/providers.dart';
import '../widgets/async_value_view.dart';

GoRouter createAppRouter(Ref ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (_, state) => authRedirect(ref.read(authStateProvider).status, state.uri.path),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SessionView()),
      GoRoute(path: '/login', builder: (_, _) => const LoginView()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterView()),
      GoRoute(
        path: '/loading',
        builder: (_, _) => const Scaffold(
          body: AsyncValueView<void>(value: AsyncLoading(), builder: _empty),
        ),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}

Widget _empty(void value) => const SizedBox.shrink();

String? authRedirect(AuthStatus status, String path) {
  if (status == AuthStatus.restoring) {
    return path == '/loading' ? null : '/loading';
  }
  final isAuthRoute = path == '/login' || path == '/register';
  if (status == AuthStatus.signedOut) return isAuthRoute ? null : '/login';
  return isAuthRoute || path == '/loading' ? '/' : null;
}
