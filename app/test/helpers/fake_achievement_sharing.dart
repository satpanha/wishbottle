import 'dart:typed_data';
import 'package:wish_bottle/features/vision/domain/achievement_sharing.dart';

class FakeAchievementSharing implements AchievementSharing {
  @override
  bool supportsImages = true;
  final texts = <String>[];
  final images = <Uint8List?>[];
  Object? failure;
  @override
  Future<ShareOutcome> share(String text, Uint8List? png) async {
    if (failure != null) throw failure!;
    texts.add(text);
    images.add(png);
    return supportsImages ? ShareOutcome.shared : ShareOutcome.textCopied;
  }
}
