import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/app.dart';
import 'package:wish_bottle/core/di/providers.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_home_repository.dart';
import '../helpers/fake_profile_repository.dart';

Future<void> loadBundledNunito() async {
  final loader = FontLoader('Nunito');
  for (final face in ['Regular', 'SemiBold', 'Bold', 'ExtraBold', 'Black']) {
    loader.addFont(rootBundle.load('assets/fonts/Nunito-$face.ttf'));
  }
  await loader.load();
  await _loadMaterialIcons();
}

Future<void> _loadMaterialIcons() async {
  final loader = FontLoader('MaterialIcons');
  loader.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await loader.load();
}

Future<void> pumpAuthApp(WidgetTester tester, FakeAuthRepository auth) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        homeRepositoryProvider.overrideWithValue(FakeHomeRepository()),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> captureRedesignGolden(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(Scaffold).first,
    matchesGoldenFile('../../../tasks/screenshots/$name'),
  );
}
