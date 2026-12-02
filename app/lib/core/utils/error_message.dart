import '../network/api_exception.dart';
import 'constants.dart';

String errorMessage(Object error) {
  if (error is! ApiException) return 'Something went wrong. Please try again.';
  if (error.statusCode != null && !serverMessageStatusCodes.contains(error.statusCode)) {
    return genericApiErrorMessage;
  }
  return error.message;
}

String? targetDateError(Object error) =>
    error is ApiException &&
        error.statusCode == 400 &&
        error.message.toLowerCase().contains('target date')
    ? error.message
    : null;
