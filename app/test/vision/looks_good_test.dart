import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wish_bottle/core/di/providers.dart';
import 'package:wish_bottle/features/vision/presentation/views/plan_review_view.dart';

import '../helpers/fake_vision_repository.dart';

void main() {
  testWidgets('tapping Looks good twice navigates only once', _doubleTap);
}

Future<void> _doubleTap(WidgetTester tester) async {
  final router = _CountingRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [visionRepositoryProvider.overrideWithValue(FakeVisionRepository())],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Looks good'));
  await tester.tap(find.text('Looks good'));
  await tester.tap(find.text('Looks good'));
  await tester.pumpAndSettle();
  expect(router.navigations, 1);
  expect(find.text('Home'), findsOneWidget);
}

class _CountingRouter extends GoRouter {
  _CountingRouter()
    : super.routingConfig(
        initialLocation: '/review',
        routingConfig: ValueNotifier(
          RoutingConfig(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const Scaffold(body: Text('Home')),
              ),
              GoRoute(
                path: '/review',
                builder: (_, _) => const PlanReviewView(visionId: 'vision-1'),
              ),
            ],
          ),
        ),
      );
  int navigations = 0;

  @override
  void go(String location, {Object? extra}) {
    navigations++;
    super.go(location, extra: extra);
  }
}
