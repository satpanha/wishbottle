import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_state.dart';
import '../../features/auth/presentation/views/login_view.dart';
import '../../features/auth/presentation/views/register_view.dart';
import '../../features/home/presentation/views/home_view.dart';
import '../../features/profile/presentation/views/profile_view.dart';
import '../../features/vision/presentation/views/create_vision_view.dart';
import '../../features/vision/presentation/views/plan_review_view.dart';
import '../../features/vision/presentation/views/visions_view.dart';
import '../di/providers.dart';
import '../widgets/async_value_view.dart';
import 'vision_detail_route.dart';
import 'plan_review_navigation_observer.dart';
import '../../features/vision/domain/activity.dart';

GoRouter createAppRouter(Ref ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  late final GoRouter router;
  router = GoRouter(
    refreshListenable: refresh,
    redirect: (_, state) => authRedirect(ref.read(authStateProvider).status, state.uri.path),
    routes: _routes(),
    observers: [
      PlanReviewNavigationObserver(
        (id) => router.go('/visions/${Uri.encodeComponent(id)}'),
        refreshHome: () {
          if (ref.mounted && ref.read(authStateProvider).status == AuthStatus.signedIn) {
            ref.invalidate(homeRepositoryProvider);
          }
        },
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}

List<RouteBase> _routes() => [
  GoRoute(path: '/', builder: (_, _) => const HomeView(), routes: _visionRoutes()),
  GoRoute(path: '/login', builder: (_, _) => const LoginView()),
  GoRoute(path: '/register', builder: (_, _) => const RegisterView()),
  GoRoute(
    path: '/loading',
    builder: (_, _) => const Scaffold(
      body: AsyncValueView<void>(value: AsyncLoading(), builder: _empty),
    ),
  ),
];

List<RouteBase> _visionRoutes() => [
  GoRoute(path: 'profile', builder: (_, _) => const ProfileView()),
  GoRoute(path: 'visions', builder: (_, _) => const VisionsView()),
  GoRoute(path: 'visions/new', builder: (_, _) => const CreateVisionView()),
  _reviewRoute(),
  GoRoute(
    path: 'visions/:id',
    name: PlanReviewNavigationObserver.detailRouteName,
    builder: (_, state) => VisionDetailRoute(
      key: ValueKey(
        '${state.pathParameters['id']}-${state.extra is Activity ? (state.extra as Activity).id : ''}',
      ),
      visionId: state.pathParameters['id']!,
      completeOnOpen: state.extra is Activity ? state.extra as Activity : null,
    ),
  ),
];

GoRoute _reviewRoute() => GoRoute(
  path: 'visions/:id/review',
  name: PlanReviewNavigationObserver.reviewRouteName,
  pageBuilder: (_, state) => MaterialPage<void>(
    key: state.pageKey,
    name: PlanReviewNavigationObserver.reviewRouteName,
    arguments: state.pathParameters['id'],
    child: PlanReviewView(visionId: state.pathParameters['id']!),
  ),
);

Widget _empty(void value) => const SizedBox.shrink();

String? authRedirect(AuthStatus status, String path) {
  if (status == AuthStatus.restoring) {
    return path == '/loading' ? null : '/loading';
  }
  final isAuthRoute = path == '/login' || path == '/register';
  if (status == AuthStatus.signedOut) return isAuthRoute ? null : '/login';
  return isAuthRoute || path == '/loading' ? '/' : null;
}
