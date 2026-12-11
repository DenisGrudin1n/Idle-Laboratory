part of 'feedback_toast_bloc.dart';

@freezed
abstract class FeedbackToastEvent with _$FeedbackToastEvent {
  const factory FeedbackToastEvent.enqueue(String message) = _Enqueue;
  const factory FeedbackToastEvent.presentationFinished() = _PresentationFinished;
  const factory FeedbackToastEvent.reset() = _Reset;
}
