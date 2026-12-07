import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../routing/app_router.dart';
import 'settings_providers.dart';

final Provider<GoRouter> routerProvider = Provider<GoRouter>((ref) {
  ref.watch(reminderLifecycleProvider);
  return createAppRouter(ref);
});
