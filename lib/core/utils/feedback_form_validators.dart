import 'package:idle_laboratory/core/constants/feedback_limits.dart';
import 'package:idle_laboratory/core/enums/feedback_validation_error.dart';

/// Pure field checks shared by [FeedbackService] and UI enablement (`canSubmit`).
abstract final class FeedbackFormValidators {
  FeedbackFormValidators._();

  /// Soft gate for the Send button (required message present; optional fields sane).
  static bool canEnableSubmit({
    required String message,
    required String name,
    required String email,
  }) {
    if (message.trim().isEmpty) return false;
    if (name.trim().length > FeedbackLimits.maxNameLength) return false;
    final trimmedEmail = email.trim();
    if (trimmedEmail.isNotEmpty &&
        (trimmedEmail.length > FeedbackLimits.maxEmailLength ||
            !FeedbackLimits.emailPattern.hasMatch(trimmedEmail))) {
      return false;
    }
    return true;
  }

  /// Full field validation (message length, optional name/email, attachment sizes).
  static List<FeedbackValidationError> fieldErrors({
    required String message,
    required String name,
    required String email,
    required Iterable<int> attachmentByteLengths,
  }) {
    final errors = <FeedbackValidationError>[];
    final trimmedMessage = message.trim();
    if (trimmedMessage.length < FeedbackLimits.minMessageLength) {
      errors.add(FeedbackValidationError.messageTooShort);
    } else if (trimmedMessage.length > FeedbackLimits.maxMessageLength) {
      errors.add(FeedbackValidationError.messageTooLong);
    }
    if (name.trim().length > FeedbackLimits.maxNameLength) {
      errors.add(FeedbackValidationError.nameTooLong);
    }
    final trimmedEmail = email.trim();
    if (trimmedEmail.isNotEmpty) {
      if (trimmedEmail.length > FeedbackLimits.maxEmailLength ||
          !FeedbackLimits.emailPattern.hasMatch(trimmedEmail)) {
        errors.add(FeedbackValidationError.emailInvalid);
      }
    }

    final sizes = attachmentByteLengths.toList(growable: false);
    if (sizes.length > FeedbackLimits.maxAttachments) {
      errors.add(FeedbackValidationError.tooManyAttachments);
    } else {
      for (final size in sizes) {
        if (size > FeedbackLimits.maxAttachmentBytes) {
          errors.add(FeedbackValidationError.attachmentTooLarge);
          break;
        }
      }
    }
    return errors;
  }
}
