import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/constants/feedback_limits.dart';
import 'package:idle_laboratory/core/enums/feedback_validation_error.dart';
import 'package:idle_laboratory/core/utils/feedback_form_validators.dart';

void main() {
  test('canEnableSubmit requires non-empty message', () {
    expect(
      FeedbackFormValidators.canEnableSubmit(message: '  ', name: '', email: ''),
      isFalse,
    );
    expect(
      FeedbackFormValidators.canEnableSubmit(message: 'ok', name: '', email: ''),
      isTrue,
    );
  });

  test('fieldErrors rejects short message and bad email together', () {
    expect(
      FeedbackFormValidators.fieldErrors(
        message: 'hi',
        name: '',
        email: 'bad',
        attachmentByteLengths: const [],
      ),
      [
        FeedbackValidationError.messageTooShort,
        FeedbackValidationError.emailInvalid,
      ],
    );
  });

  test('fieldErrors rejects oversized attachment', () {
    expect(
      FeedbackFormValidators.fieldErrors(
        message: 'Something broke in crafting.',
        name: '',
        email: '',
        attachmentByteLengths: [FeedbackLimits.maxAttachmentBytes + 1],
      ),
      [FeedbackValidationError.attachmentTooLarge],
    );
  });
}
