import 'package:freezed_annotation/freezed_annotation.dart';

part 'achievements_progress_model.freezed.dart';
part 'achievements_progress_model.g.dart';

@freezed
abstract class AchievementEntryModel with _$AchievementEntryModel {
  const factory AchievementEntryModel({
    int? unlockedAtEpochMs,
    @Default(0) int tierProgress,
  }) = _AchievementEntryModel;

  factory AchievementEntryModel.fromJson(Map<String, dynamic> json) => _$AchievementEntryModelFromJson(json);
}

/// Persisted achievement unlocks + meta needed to evaluate missable / habit goals.
@freezed
abstract class AchievementsProgressModel with _$AchievementsProgressModel {
  const factory AchievementsProgressModel({
    @Default(<String, AchievementEntryModel>{}) Map<String, AchievementEntryModel> entries,

    /// Distinct launch calendar days (`yyyy-MM-dd`) for Still Breathing.
    @Default(<String>[]) List<String> launchDayKeys,

    /// [MainNavigationTab.name] values visited at least once.
    @Default(<String>[]) List<String> visitedMainTabs,

    /// Sessions where Bloodstone detail was opened before owning one.
    @Default(0) int bloodstoneDetailSessionCount,

    /// First non-base material ever crafted (name), for Opposite Elements.
    String? firstMidTierMaterialId,

    /// True once any two-reagent merge craft has completed.
    @Default(false) bool hasCompletedMerge,

    /// Set when Dark Matter unlocks while research completion is still under 50%.
    @Default(false) bool unlockedDarkMatterBeforeHalfResearch,

    /// One-shot event flags (survive so unlocks stay even if UI hooks are missed later).
    @Default(false) bool tutorialCompleted,
    @Default(false) bool tutorialReplayed,
    @Default(false) bool scientificNotationEnabled,
    @Default(false) bool statisticsFullyScrolled,
    @Default(false) bool openedBloodstoneBeforeOwned,
    @Default(false) bool nightShiftTriggered,
    @Default(false) bool labGhostTriggered,
    @Default(false) bool payAsYouGoTriggered,
    @Default(false) bool coldFeetTriggered,
    @Default(false) bool precisionBulkTriggered,
    @Default(false) bool wasteNotTriggered,
    @Default(false) bool speedrunTriggered,
    @Default(false) bool eyesElsewhereTriggered,
    @Default(false) bool bestRunTriggered,
    @Default(false) bool quickLoopTriggered,
    @Default(false) bool emptyTheTankTriggered,
    @Default(false) bool endingSequenceCompleted,
    @Default(false) bool efficientDestinyTriggered,
    @Default(false) bool firstDropTriggered,
    @Default(false) bool heartOfTheDeepTriggered,
    @Default(false) bool tenDistantPingsTriggered,
  }) = _AchievementsProgressModel;

  factory AchievementsProgressModel.fromJson(Map<String, dynamic> json) =>
      _$AchievementsProgressModelFromJson(json);

  factory AchievementsProgressModel.initial() => const AchievementsProgressModel();
}
