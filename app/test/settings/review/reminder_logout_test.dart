import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_bottle/features/settings/data/reminder_auth_repository.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/vision_test_container.dart';

void main() {
  test('failed reminder cleanup cannot prevent authentication logout', _failure);
  test('stalled reminder cleanup cannot delay authentication logout', _stalled);
}

Future<void> _failure() async {
  final auth = FakeAuthRepository();
  final repo = ReminderAuthRepository(auth, () async => throw StateError('native failure'));
  await repo.logout();
  await settleProviders();
  expect(auth.logoutCalls, 1);
}

Future<void> _stalled() async {
  final auth = FakeAuthRepository();
  final pending = Completer<void>();
  final repo = ReminderAuthRepository(auth, () => pending.future);
  var finished = false;
  final logout = repo.logout().then((_) => finished = true);
  await settleProviders();
  expect(auth.logoutCalls, 1);
  expect(finished, isTrue);
  pending.complete();
  await logout;
}
