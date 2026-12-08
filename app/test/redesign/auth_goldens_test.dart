import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/features/auth/presentation/widgets/auth_header.dart';

import '../helpers/fake_auth_repository.dart';
import 'runtime_helpers.dart';

void main() {
  setUpAll(loadBundledNunito);
  testWidgets('Login and Sign-up use bundled Nunito', _screens);
}

Future<void> _screens(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await pumpAuthApp(tester, FakeAuthRepository());
  await tester.ensureVisible(find.byType(AuthHeader));
  await tester.pumpAndSettle();
  await captureRedesignGolden(tester, 'login_390.png');
  await tester.tap(find.text('New here? Create an account'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byType(AuthHeader));
  await tester.pumpAndSettle();
  await captureRedesignGolden(tester, 'signup_390.png');
}
