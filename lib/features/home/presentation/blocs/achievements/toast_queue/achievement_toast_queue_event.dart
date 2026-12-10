part of 'achievement_toast_queue_bloc.dart';

@freezed
abstract class AchievementToastQueueEvent with _$AchievementToastQueueEvent {
  const factory AchievementToastQueueEvent.enqueue(AchievementToastEvent toast) = _Enqueue;
  const factory AchievementToastQueueEvent.presentationFinished() = _PresentationFinished;
  /// Clears current + pending (host dispose / tear-down).
  const factory AchievementToastQueueEvent.reset() = _Reset;
}
