import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/plan_validation.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/plan_entry.dart';

class PlanFormControllers {
  PlanFormControllers({PlanEntry? entry})
    : title = TextEditingController(text: entry?.title),
      description = TextEditingController(text: entry?.description),
      date = TextEditingController(text: entry?.date),
      minutes = TextEditingController(text: entry?.minutes?.toString());
  final TextEditingController title, description, date, minutes;

  void dispose() {
    title.dispose();
    description.dispose();
    date.dispose();
    minutes.dispose();
  }
}

class PlanFormFields extends StatelessWidget {
  const PlanFormFields({
    super.key,
    required this.controllers,
    this.enabled = true,
    this.showDescription = true,
    this.dateLabel,
    this.showMinutes = false,
    this.dateError,
    this.titleHint,
    this.descriptionHint,
    this.dateHint,
  });
  final PlanFormControllers controllers;
  final bool enabled, showDescription, showMinutes;
  final String? dateLabel;
  final String? dateError;
  final String? titleHint, descriptionHint, dateHint;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _field(controllers.title, 'Title', validateTitle, hint: titleHint),
      if (showDescription)
        _field(
          controllers.description,
          'Description',
          validateDescription,
          lines: 3,
          hint: descriptionHint,
        ),
      if (dateLabel != null)
        _field(controllers.date, dateLabel!, validatePlanDate, error: dateError, hint: dateHint),
      if (showMinutes)
        _field(
          controllers.minutes,
          'Estimated minutes',
          validateMinutes,
          keyboard: TextInputType.number,
        ),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String?) validator, {
    int lines = 1,
    TextInputType? keyboard,
    String? error,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: AppTextField(
      controller: controller,
      label: label,
      hintText: hint,
      validator: validator,
      enabled: enabled,
      maxLines: lines,
      keyboardType: keyboard,
      errorText: error,
    ),
  );
}
