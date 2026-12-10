part of 'achievement_toast_queue_bloc.dart';

@freezed
abstract class AchievementToastQueueState with _$AchievementToastQueueState {
  const factory AchievementToastQueueState({
    AchievementToastEvent? current,
    @Default(<AchievementToastEvent>[]) List<AchievementToastEvent> pending,
    @Default(false) bool isPresenting,
    @Default(0) int presentationEpoch,
  }) = _AchievementToastQueueState;
}
