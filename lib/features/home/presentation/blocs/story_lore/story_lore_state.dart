part of 'story_lore_bloc.dart';

@freezed
abstract class StoryLoreState with _$StoryLoreState {
  const factory StoryLoreState({
    @Default(<StoryBeatId, bool>{}) Map<StoryBeatId, bool> seenBeats,
    @Default(<TutorialSegmentId, bool>{}) Map<TutorialSegmentId, bool> seenTutorialSegments,
    StoryBeatId? pendingBeat,
    @Default(false) bool hasSeenEnding,
    @Default(false) bool isEndingPlaying,
    @Default(false) bool pendingEndingPlay,
    @Default(false) bool hasSeenOnboarding,
    @Default(false) bool pendingOnboardingPlay,
    @Default(0) int prologuePageIndex,
  }) = _StoryLoreState;

  factory StoryLoreState.initial(StoryLoreService service) {
    final seenTutorials = {
      for (final segment in TutorialSegmentId.values) segment: service.isTutorialSegmentSeen(segment),
    };
    final hasSeenOnboarding = seenTutorials[TutorialSegmentId.onboarding] ?? false;
    return StoryLoreState(
      seenBeats: {for (final beat in StoryBeatId.values) beat: service.isBeatSeen(beat)},
      seenTutorialSegments: seenTutorials,
      hasSeenEnding: service.isEndingSeen(),
      hasSeenOnboarding: hasSeenOnboarding,
      pendingOnboardingPlay: !hasSeenOnboarding,
    );
  }
  const StoryLoreState._();

  bool get isPrologueLastPage => prologuePageIndex >= StoryConstants.prologuePageCount - 1;

  bool hasSeenTutorialSegment(TutorialSegmentId segment) =>
      seenTutorialSegments[segment] ?? false;
}
