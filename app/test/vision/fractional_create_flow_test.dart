import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/stub_adapter.dart';
import '../helpers/t7_widget_app.dart';

void main() {
  testWidgets(
    'fractional feasibility travels from create HTTP response to review',
    _create,
  );
}

Future<void> _create(WidgetTester tester) async {
  final adapter = await _pump(tester);
  await openCreateVision(tester);
  await tester.enterText(find.byType(TextFormField).first, 'Learn');
  await tester.enterText(find.byType(TextFormField).last, '2026-12-31');
  await tapT7(tester, find.text('MAKE MY PLAN'));
  expect(
    adapter.requests.where((r) => r.path == '/visions' && r.method == 'POST'),
    hasLength(1),
  );
  expect(find.text('Plan review'), findsOneWidget);
  expect(find.text('Feasibility: 85.5/100'), findsOneWidget);
}

Future<StubAdapter> _pump(WidgetTester tester) async {
  final adapter = StubAdapter(_response);
  final dio = Dio()..httpClientAdapter = adapter;
  addTearDown(dio.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository()..restoredUser = testUser,
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  return adapter;
}

ResponseBody _response(RequestOptions request) =>
    jsonResponse(switch (request.path) {
      '/me' => userJson,
      '/today' => todayJson,
      '/visions' when request.method == 'GET' => [visionJson],
      _ => {
        ...visionJson,
        'feasibility': {
          'score': 85.5,
          'note': 'Small steps.',
          'suggestedTargetDate': null,
        },
      },
    }, status: request.method == 'POST' ? 201 : 200);
