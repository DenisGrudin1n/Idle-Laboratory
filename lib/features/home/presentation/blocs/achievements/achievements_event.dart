part of 'achievements_bloc.dart';

@freezed
abstract class AchievementsEvent with _$AchievementsEvent {
  /// Reserved for future load/refresh from AchievementsService.
  const factory AchievementsEvent.started() = _Started;
}
