import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/primary_button.dart';
import '../../../../core/utils/constants.dart';
import '../../domain/plan_entry.dart';
import '../vision_state.dart';
import 'plan_form_fields.dart';

class PlanEntryDialog extends StatefulWidget {
  const PlanEntryDialog({super.key, required this.entry, required this.save});
  final PlanEntry entry;
  final Future<PlanSaveResult> Function(PlanEntry) save;

  @override
  State<PlanEntryDialog> createState() => _PlanEntryDialogState();
}

class _PlanEntryDialogState extends State<PlanEntryDialog> {
  final _form = GlobalKey<FormState>();
  late final _fields = PlanFormControllers(entry: widget.entry);
  bool _saving = false;
  PlanSaveResult? _result;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('Edit plan'),
      content: SizedBox(
        width: formWidth,
        child: SingleChildScrollView(child: _content()),
      ),
      actions: _actions,
    ),
  );

  List<Widget> get _actions => [
    TextButton(
      onPressed: _saving ? null : () => Navigator.pop(context),
      child: const Text('Cancel'),
    ),
    PrimaryButton(
      label: _result?.succeeded == false ? 'Retry' : 'Save',
      isLoading: _saving,
      onPressed: _save,
    ),
  ];

  Widget _content() => Form(
    key: _form,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlanFormFields(
          controllers: _fields,
          enabled: !_saving,
          showDescription: widget.entry.description != null,
          dateLabel: widget.entry.date == null ? null : widget.entry.dateLabel,
          showMinutes: widget.entry.minutes != null,
          dateError: _result?.dateError,
        ),
        if (_result?.error != null && _result?.dateError == null) Text(_result!.error!),
      ],
    ),
  );

  PlanEntry _draft() => widget.entry.copyWith(
    title: _fields.title.text.trim(),
    description: widget.entry.description == null ? null : _fields.description.text,
    date: widget.entry.date == null ? null : _fields.date.text,
    minutes: int.tryParse(_fields.minutes.text),
  );

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final result = await widget.save(_draft());
    if (!mounted) return;
    setState(() {
      _saving = false;
      _result = result;
    });
    if (result.succeeded) Navigator.pop(context);
  }
}
