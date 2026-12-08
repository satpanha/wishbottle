import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/core/widgets/app_bottom_nav.dart';
import 'package:wish_bottle/features/today/domain/today_result.dart';

import '../helpers/fake_home_repository.dart';
import '../helpers/fake_vision_repository.dart';
import '../helpers/t6_widget_app.dart';
import '../helpers/t7_widget_app.dart';
import 'runtime_helpers.dart';
import 'layout_test_helpers.dart';

void main() {
  setUpAll(loadBundledNunito);
  testWidgets('captures the requested phone screens', _captureScreens);
  testWidgets('captures narrow cards at normal text', _captureNarrowCards);
}

Future<void> _captureScreens(WidgetTester tester) async {
  setPhone(tester);
  await _captureEmptyHome(tester);
  await _captureCreate(tester);
  await _captureDetail(tester);
  await _captureProfile(tester);
}

Future<void> _captureNarrowCards(WidgetTester tester) async {
  setPhone(tester, width: 320);
  await pumpT6(tester, FakeVisionRepository());
  await tapT7(tester, find.byTooltip('Profile'));
  await _capture(tester, 'profile_320.png');
  await tapT7(tester, find.byTooltip('Visions'));
  await _capture(tester, 'visions_320.png');
}

Future<void> _captureEmptyHome(WidgetTester tester) async {
  final home = FakeHomeRepository();
  home.current = home.current.copyWith(
    visions: [],
    today: TodayResult(
      date: '2026-12-08',
      completedToday: 0,
      totalToday: 0,
      items: [],
    ),
  );
  await pumpT6(tester, FakeVisionRepository(), home: home);
  await _capture(tester, 'home_empty_390.png');
}

Future<void> _captureCreate(WidgetTester tester) async {
  await tapT7(tester, find.text('MAKE A WISH'));
  await _capture(tester, 'create_390.png');
}

Future<void> _captureDetail(WidgetTester tester) async {
  await pumpT6(tester, FakeVisionRepository());
  await tapT7(tester, find.byTooltip('Visions'));
  await _capture(tester, 'visions_390.png');
  await tapT7(tester, find.text('Learn').first);
  await _capture(tester, 'detail_390.png');
}

Future<void> _captureProfile(WidgetTester tester) async {
  await pumpT6(tester, FakeVisionRepository());
  await tapT7(tester, find.byTooltip('Profile'));
  expect(
    tester.widget<AppBottomNav>(find.byType(AppBottomNav)).current,
    AppTab.profile,
  );
  await _capture(tester, 'profile_390.png');
}

Future<void> _capture(WidgetTester tester, String name) async {
  await captureRedesignGolden(tester, name);
}
