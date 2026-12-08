import 'package:material_ui/material_ui.dart';

enum AppStatusKind { loading, empty, error }

class AppStatusView extends StatelessWidget {
  const AppStatusView.loading({super.key, required this.message})
    : kind = AppStatusKind.loading,
      actionLabel = null,
      onAction = null;
  const AppStatusView.empty({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  }) : kind = AppStatusKind.empty;
  const AppStatusView.error({
    super.key,
    this.message = 'Something went wrong. Please try again.',
    this.actionLabel,
    this.onAction,
  }) : kind = AppStatusKind.error;

  final AppStatusKind kind;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Semantics(
    key: kind == AppStatusKind.loading
        ? const ValueKey('app-status-live-region')
        : null,
    label: kind == AppStatusKind.loading ? message : null,
    liveRegion: kind == AppStatusKind.loading,
    container: true,
    excludeSemantics: kind == AppStatusKind.loading,
    child: _content(context),
  );

  Widget _content(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _indicator(context),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onAction != null && actionLabel != null)
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    ),
  );

  Widget _indicator(BuildContext context) => kind == AppStatusKind.loading
      ? CircularProgressIndicator(semanticsLabel: message)
      : Icon(_icon, color: _color(context), size: 32);

  IconData get _icon =>
      kind == AppStatusKind.error ? Icons.error_outline : Icons.inbox_outlined;

  Color _color(BuildContext context) => kind == AppStatusKind.error
      ? Theme.of(context).colorScheme.error
      : Theme.of(context).colorScheme.primary;
}
