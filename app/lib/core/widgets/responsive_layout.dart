import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

bool usesLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(AppLayout.textReferenceSize) >
    AppLayout.largeTextSize;

bool stacksCards(BuildContext context) =>
    MediaQuery.sizeOf(context).width < AppLayout.compactWidth ||
    usesLargeText(context);
