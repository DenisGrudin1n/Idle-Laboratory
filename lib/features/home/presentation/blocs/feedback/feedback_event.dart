part of 'feedback_bloc.dart';

@freezed
abstract class FeedbackEvent with _$FeedbackEvent {
  const factory FeedbackEvent.messageChanged(String message) = _MessageChanged;
  const factory FeedbackEvent.nameChanged(String name) = _NameChanged;
  const factory FeedbackEvent.emailChanged(String email) = _EmailChanged;
  const factory FeedbackEvent.categoryChanged(FeedbackCategory category) = _CategoryChanged;
  const factory FeedbackEvent.attachmentAdded(FeedbackAttachment attachment) = _AttachmentAdded;
  const factory FeedbackEvent.attachmentRemoved(String id) = _AttachmentRemoved;
  const factory FeedbackEvent.submit() = _Submit;
  const factory FeedbackEvent.retryQueued() = _RetryQueued;
  const factory FeedbackEvent.clearStatus() = _ClearStatus;
  const factory FeedbackEvent.surfaceValidation(FeedbackValidationError error) = _SurfaceValidation;
}
