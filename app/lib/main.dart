import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/theme/font_license.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicense();
  runApp(const ProviderScope(child: App()));
}
