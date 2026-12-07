import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _nunitoLicense = 'assets/fonts/OFL.txt';

void registerFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString(_nunitoLicense);
    yield LicenseEntryWithLineBreaks(const ['Nunito'], text);
  });
}
