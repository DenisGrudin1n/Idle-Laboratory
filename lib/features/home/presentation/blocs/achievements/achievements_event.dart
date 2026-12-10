part of 'achievements_bloc.dart';

@freezed
abstract class AchievementsEvent with _$AchievementsEvent {
  const factory AchievementsEvent.started() = _Started;
  const factory AchievementsEvent.setWatching({required bool watching}) = _SetWatching;
  const factory AchievementsEvent.progressUpdated(AchievementsProgressModel progress) = _ProgressUpdated;
  const factory AchievementsEvent.toastReceived(AchievementToastEvent toast) = _ToastReceived;
  const factory AchievementsEvent.mainTabVisited(MainNavigationTab tab) = _MainTabVisited;
  const factory AchievementsEvent.statisticsScrolledToEnd() = _StatisticsScrolledToEnd;
  const factory AchievementsEvent.tutorialCompleted() = _TutorialCompleted;
  const factory AchievementsEvent.tutorialReplayed() = _TutorialReplayed;
  const factory AchievementsEvent.scientificNotationEnabled() = _ScientificNotationEnabled;
  const factory AchievementsEvent.bloodstoneDetailOpened() = _BloodstoneDetailOpened;
  const factory AchievementsEvent.endingSequenceCompleted() = _EndingSequenceCompleted;
  const factory AchievementsEvent.debugTriggerTestAchievement() = _DebugTriggerTestAchievement;
}
