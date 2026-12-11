part of 'feedback_bloc.dart';

@freezed
abstract class FeedbackState with _$FeedbackState {
  const factory FeedbackState({
    @Default('') String message,
    @Default('') String name,
    @Default('') String email,
    @Default(FeedbackCategory.bug) FeedbackCategory category,
    @Default(<FeedbackAttachment>[]) List<FeedbackAttachment> attachments,
    @Default(false) bool isSubmitting,
    @Default(false) bool showValidation,
    @Default(false) bool submitFailed,
    @Default(false) bool didSucceed,
    @Default(false) bool hasQueued,
    @Default(<FeedbackValidationError>[]) List<FeedbackValidationError> validationErrors,
  }) = _FeedbackState;

  const FeedbackState._();

  /// Enables Send when required fields are filled. Length / format rules still run on submit.
  bool get canSubmit {
    if (isSubmitting) return false;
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
}
