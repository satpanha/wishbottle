import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wish_bottle/features/vision/data/platform_achievement_sharing.dart';
import 'package:wish_bottle/features/vision/domain/achievement_sharing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('web fallback copies only server text with no share sheet or file download', _web);
}

Future<void> _web() async {
  final calls = <MethodCall>[];
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    calls.add(call);
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
  final sharing = PlatformAchievementSharing(SharePlus.instance, web: true);
  expect(sharing.supportsImages, isFalse);
  expect(await sharing.share('Server achievement', null), ShareOutcome.textCopied);
  expect(calls.single.method, 'Clipboard.setData');
  expect(calls.single.arguments, {'text': 'Server achievement'});
}
