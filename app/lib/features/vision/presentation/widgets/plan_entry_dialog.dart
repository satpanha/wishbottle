import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/primary_button.dart';
import '../../../../core/utils/constants.dart';
import '../../domain/plan_entry.dart';
import 'plan_form_fields.dart';

class PlanEntryDialog extends StatefulWidget {
  const PlanEntryDialog({super.key, required this.entry});
  final PlanEntry entry;

  @override
  State<PlanEntryDialog> createState() => _PlanEntryDialogState();
}

class _PlanEntryDialogState extends State<PlanEntryDialog> {
  final _form = GlobalKey<FormState>();
  late final _fields = PlanFormControllers(entry: widget.entry);

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit plan'),
    content: SizedBox(
      width: formWidth,
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: PlanFormFields(
            controllers: _fields,
            showDescription: widget.entry.description != null,
            dateLabel: widget.entry.date == null ? null : widget.entry.dateLabel,
            showMinutes: widget.entry.minutes != null,
          ),
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      PrimaryButton(label: 'Save', onPressed: _save),
    ],
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      widget.entry.copyWith(
        title: _fields.title.text.trim(),
        description: widget.entry.description == null ? null : _fields.description.text,
        date: widget.entry.date == null ? null : _fields.date.text,
        minutes: int.tryParse(_fields.minutes.text),
      ),
    );
  }
}
