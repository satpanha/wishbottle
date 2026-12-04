import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/di/providers.dart';
import '../../domain/constants.dart';
import '../reminder_state.dart';

class ReminderTile extends ConsumerWidget {
  const ReminderTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reminderStateProvider);
    final vm = ref.read(reminderViewModelProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('Reminder'),
          value: state.setting.enabled,
          subtitle: Text(state.available ? 'A kind daily nudge' : reminderUnavailable),
          onChanged: state.available && !state.busy ? vm.setEnabled : null,
        ),
        if (state.available)
          ListTile(
            title: const Text('Reminder time'),
            trailing: Text(_time(state).format(context)),
            onTap: state.busy ? null : () => _pickTime(context, ref, state),
          ),
        if (state.busy) const LinearProgressIndicator(semanticsLabel: 'Updating reminder'),
        if (state.message != null) Text(state.message!),
      ],
    );
  }

  TimeOfDay _time(ReminderState state) =>
      TimeOfDay(hour: state.setting.hour, minute: state.setting.minute);

  Future<void> _pickTime(BuildContext context, WidgetRef ref, ReminderState state) async {
    final time = await showTimePicker(context: context, initialTime: _time(state));
    if (time != null && context.mounted) {
      await ref.read(reminderViewModelProvider).changeTime(time.hour, time.minute);
    }
  }
}
