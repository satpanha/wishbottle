import 'dart:typed_data';

enum ShareOutcome { shared, textShared, textCopied }

abstract interface class AchievementSharing {
  bool get supportsImages;
  Future<ShareOutcome> share(String text, Uint8List? png);
}
