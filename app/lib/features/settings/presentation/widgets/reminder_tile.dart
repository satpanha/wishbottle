import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/constants.dart';
import '../reminder_state.dart';

class ReminderTile extends ConsumerWidget {
  const ReminderTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reminderStateProvider);
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: WishBottleColors.border, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          children: [
            _switch(ref, state),
            if (state.available) _timeTile(context, ref, state),
            if (state.busy) const LinearProgressIndicator(semanticsLabel: 'Updating reminder'),
            if (state.message != null) _message(state.message!),
            if (state.available && state.message != null) _retry(ref, state),
          ],
        ),
      ),
    );
  }

  Widget _switch(WidgetRef ref, ReminderState state) => SwitchListTile(
    title: const Text('Reminder', style: TextStyle(fontWeight: FontWeight.w900)),
    subtitle: Text(state.available ? 'A kind daily nudge' : reminderUnavailable),
    value: state.setting.enabled,
    onChanged: state.available && !state.busy
        ? ref.read(reminderViewModelProvider).setEnabled
        : null,
  );

  Widget _timeTile(BuildContext context, WidgetRef ref, ReminderState state) => ListTile(
    title: const Text('Reminder time', style: TextStyle(fontWeight: FontWeight.w900)),
    trailing: Text(
      _time(state).format(context),
      style: const TextStyle(
        color: WishBottleColors.darkPurple,
        fontWeight: FontWeight.w900,
      ),
    ),
    onTap: state.busy ? null : () => _pickTime(context, ref, state),
  );

  Widget _message(String value) => Padding(
    padding: const EdgeInsets.all(8),
    child: Text(value),
  );

  Widget _retry(WidgetRef ref, ReminderState state) => TextButton(
    onPressed: state.busy ? null : ref.read(reminderViewModelProvider).reconcile,
    child: const Text('Retry reminder'),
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
