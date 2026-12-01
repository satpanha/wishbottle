import 'constants.dart';

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email.';
  if (email.length > maximumEmailLength || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Enter a valid email address.';
  }
  return null;
}

String? validatePassword(String? value) {
  if ((value?.length ?? 0) < minimumPasswordLength) {
    return 'Use at least $minimumPasswordLength characters.';
  }
  return null;
}

String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Enter your name.';
  if (value.trim().length > maximumNameLength) return 'Use a shorter name.';
  return null;
}

String? validateLoginPassword(String? value) =>
    value == null || value.isEmpty ? 'Enter your password.' : null;
