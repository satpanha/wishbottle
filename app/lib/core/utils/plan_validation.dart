import 'constants.dart';

String? validateTitle(String? value) {
  if (value == null || value.trim().isEmpty) return 'Enter a title.';
  return value.trim().length > maximumTitleLength
      ? 'Use at most $maximumTitleLength characters.'
      : null;
}

String? validateDescription(String? value) => (value?.length ?? 0) > maximumDescriptionLength
    ? 'Use at most $maximumDescriptionLength characters.'
    : null;

String? validatePlanDate(String? value) {
  final date = value ?? '';
  final parsed = DateTime.tryParse(date);
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) ||
      parsed == null ||
      parsed.toIso8601String().substring(0, 10) != date) {
    return 'Use a valid date: YYYY-MM-DD.';
  }
  return null;
}

String? validateMinutes(String? value) {
  final minutes = int.tryParse(value ?? '');
  return minutes == null || minutes < minimumActivityMinutes || minutes > maximumActivityMinutes
      ? 'Choose $minimumActivityMinutes–$maximumActivityMinutes minutes.'
      : null;
}
