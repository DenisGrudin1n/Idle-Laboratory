part of 'story_lore_bloc.dart';

@freezed
class StoryLoreEvent with _$StoryLoreEvent {
  const factory StoryLoreEvent.milestoneReached(StoryBeatId beat) = _MilestoneReached;
  const factory StoryLoreEvent.beatDismissed() = _BeatDismissed;
  const factory StoryLoreEvent.debugShow(StoryBeatId beat) = _DebugShow;
  const factory StoryLoreEvent.endingTriggered() = _EndingTriggered;
  const factory StoryLoreEvent.endingSequenceCompleted() = _EndingSequenceCompleted;
  const factory StoryLoreEvent.debugReplayEnding() = _DebugReplayEnding;
  const factory StoryLoreEvent.prologuePageChanged(int pageIndex) = _ProloguePageChanged;
  const factory StoryLoreEvent.prologueNextPage() = _PrologueNextPage;
  const factory StoryLoreEvent.prologueReset() = _PrologueReset;
  const factory StoryLoreEvent.onboardingCompleted() = _OnboardingCompleted;
  const factory StoryLoreEvent.replayOnboarding() = _ReplayOnboarding;
  const factory StoryLoreEvent.tutorialSegmentCompleted(TutorialSegmentId segment) =
      _TutorialSegmentCompleted;
  const factory StoryLoreEvent.storyMusicStarted(StoryMusicTrack track) = _StoryMusicStarted;
  const factory StoryLoreEvent.storyMusicStopped() = _StoryMusicStopped;
}
