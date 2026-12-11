import 'package:idle_laboratory/core/enums/feedback_error_placement.dart';
import 'package:idle_laboratory/features/home/domain/services/feedback_service.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';

extension FeedbackValidationErrorExt on FeedbackValidationError {
  FeedbackErrorPlacement get placement => switch (this) {
        FeedbackValidationError.nameTooLong => FeedbackErrorPlacement.name,
        FeedbackValidationError.emailInvalid => FeedbackErrorPlacement.email,
        FeedbackValidationError.messageTooShort ||
        FeedbackValidationError.messageTooLong =>
          FeedbackErrorPlacement.message,
        FeedbackValidationError.tooManyAttachments ||
        FeedbackValidationError.attachmentTooLarge ||
        FeedbackValidationError.attachmentUploadFailed =>
          FeedbackErrorPlacement.attachments,
        FeedbackValidationError.notConfigured ||
        FeedbackValidationError.cooldown =>
          FeedbackErrorPlacement.form,
      };

  String localize(AppLocalizations l10n) => switch (this) {
        FeedbackValidationError.notConfigured => l10n.feedbackNotConfigured,
        FeedbackValidationError.messageTooShort => l10n.feedbackMessageTooShort,
        FeedbackValidationError.messageTooLong => l10n.feedbackMessageTooLong,
        FeedbackValidationError.nameTooLong => l10n.feedbackNameTooLong,
        FeedbackValidationError.emailInvalid => l10n.feedbackEmailInvalid,
        FeedbackValidationError.tooManyAttachments => l10n.feedbackTooManyAttachments,
        FeedbackValidationError.attachmentTooLarge => l10n.feedbackAttachmentTooLarge,
        FeedbackValidationError.attachmentUploadFailed => l10n.feedbackAttachmentUploadFailed,
        FeedbackValidationError.cooldown => l10n.feedbackCooldown,
      };
}
