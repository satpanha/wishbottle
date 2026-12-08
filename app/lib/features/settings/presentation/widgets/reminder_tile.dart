import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/di/providers.dart';
import '../../domain/constants.dart';
import '../reminder_state.dart';

class ReminderTile extends ConsumerWidget {
  const ReminderTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reminderStateProvider);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _switch(ref, state),
          if (state.available) ...[
            const Divider(height: AppSizes.borderWidth),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              title: const Text('Reminder time'),
              trailing: Text(_time(state).format(context)),
              onTap: state.busy ? null : () => _pickTime(context, ref, state),
            ),
          ],
          if (state.busy) const LinearProgressIndicator(semanticsLabel: 'Updating reminder'),
          if (state.message != null)
            Padding(padding: const EdgeInsets.all(AppSpacing.s12), child: Text(state.message!)),
          if (state.available && state.message != null)
            TextButton(
              onPressed: state.busy ? null : ref.read(reminderViewModelProvider).reconcile,
              child: const Text('Retry reminder'),
            ),
        ],
      ),
    );
  }

  Widget _switch(WidgetRef ref, ReminderState state) => SwitchListTile(
    title: const Text('Reminder'),
    value: state.setting.enabled,
    subtitle: Text(state.available ? 'A kind daily nudge' : reminderUnavailable),
    onChanged: state.available && !state.busy
        ? ref.read(reminderViewModelProvider).setEnabled
        : null,
  );

  TimeOfDay _time(ReminderState state) =>
      TimeOfDay(hour: state.setting.hour, minute: state.setting.minute);

  Future<void> _pickTime(BuildContext context, WidgetRef ref, ReminderState state) async {
    final time = await showTimePicker(context: context, initialTime: _time(state));
    if (time != null && context.mounted) {
      await ref.read(reminderViewModelProvider).changeTime(time.hour, time.minute);
    }
  }
}
