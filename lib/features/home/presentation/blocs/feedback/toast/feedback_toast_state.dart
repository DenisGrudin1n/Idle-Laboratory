part of 'feedback_toast_bloc.dart';

@freezed
abstract class FeedbackToastState with _$FeedbackToastState {
  const factory FeedbackToastState({
    String? currentMessage,
    @Default(<String>[]) List<String> pending,
    @Default(0) int presentationEpoch,
  }) = _FeedbackToastState;
}
