import 'package:idle_laboratory/core/enums/feedback_validation_error.dart';

class FeedbackValidationException implements Exception {
  FeedbackValidationException(this.errors) : assert(errors.isNotEmpty, 'errors required');

  final List<FeedbackValidationError> errors;
}
