import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../domain/achievement_sharing.dart';
import '../domain/constants.dart';

class PlatformAchievementSharing implements AchievementSharing {
  const PlatformAchievementSharing(this.plugin, {this.web = kIsWeb});
  final SharePlus plugin;
  final bool web;

  @override
  bool get supportsImages => !web && defaultTargetPlatform != TargetPlatform.linux;

  @override
  Future<ShareOutcome> share(String text, Uint8List? png) async {
    if (web) {
      await Clipboard.setData(ClipboardData(text: text));
      return ShareOutcome.textCopied;
    }
    await plugin.share(
      ShareParams(
        text: text,
        files: png == null ? null : [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: png == null ? null : [achievementImageName],
      ),
    );
    return png == null ? ShareOutcome.textShared : ShareOutcome.shared;
  }
}
