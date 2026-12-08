import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_status_view.dart';

class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loadingMessage = 'Loading',
  });
  final AsyncValue<T> value;
  final Widget Function(T) builder;
  final VoidCallback? onRetry;
  final String loadingMessage;

  @override
  Widget build(BuildContext context) => value.when(
    loading: () => AppStatusView.loading(message: loadingMessage),
    error: (_, _) =>
        AppStatusView.error(onAction: onRetry, actionLabel: onRetry == null ? null : 'Try again'),
    data: builder,
  );
}
