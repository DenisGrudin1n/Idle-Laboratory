import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/constants/story_constants.dart';
import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/core/enums/story_music_track.dart';
import 'package:idle_laboratory/core/enums/tutorial_segment_id.dart';
import 'package:idle_laboratory/features/home/domain/services/audio_service.dart';
import 'package:idle_laboratory/features/home/domain/services/story_lore_service.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/story_lore/story_lore_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockStoryLoreService extends Mock implements StoryLoreService {}

class _MockAudioService extends Mock implements AudioService {}

void main() {
  late _MockStoryLoreService storyLoreService;
  late _MockAudioService audioService;

  setUpAll(() {
    registerFallbackValue(StoryBeatId.darkMatterUnlocked);
    registerFallbackValue(TutorialSegmentId.onboarding);
    registerFallbackValue(StoryMusicTrack.intro);
  });

  setUp(() {
    storyLoreService = _MockStoryLoreService();
    audioService = _MockAudioService();
    when(() => storyLoreService.isBeatSeen(any())).thenReturn(false);
    when(() => storyLoreService.isEndingSeen()).thenReturn(false);
    when(() => storyLoreService.isTutorialSegmentSeen(any())).thenReturn(false);
    when(() => storyLoreService.markSeen(any())).thenAnswer((_) async {});
    when(() => storyLoreService.markEndingSeen()).thenAnswer((_) async {});
    when(() => storyLoreService.markTutorialSegmentSeen(any())).thenAnswer((_) async {});
    when(() => storyLoreService.resetBeat(any())).thenAnswer((_) async {});
    when(() => storyLoreService.resetEndingSeen()).thenAnswer((_) async {});
    when(() => storyLoreService.resetAllTutorialSegments()).thenAnswer((_) async {});
    when(() => storyLoreService.debugReplayEnding()).thenAnswer((_) async {});
    when(() => storyLoreService.milestoneBeats$).thenAnswer((_) => const Stream<StoryBeatId>.empty());
    when(() => storyLoreService.endingTrigger$).thenAnswer((_) => const Stream<void>.empty());
    when(() => audioService.playStoryMusic(any(), loop: any(named: 'loop'))).thenAnswer((_) async {});
    when(() => audioService.stopStoryMusic()).thenAnswer((_) async {});
  });

  StoryLoreBloc buildBloc() => StoryLoreBloc(storyLoreService, audioService);

  test('milestoneReached queues beat when not seen', () {
    final bloc = buildBloc()..add(const StoryLoreEvent.milestoneReached(StoryBeatId.darkMatterUnlocked));

    expectLater(
      bloc.stream,
      emits(
        isA<StoryLoreState>().having(
          (s) => s.pendingBeat,
          'pendingBeat',
          StoryBeatId.darkMatterUnlocked,
        ),
      ),
    );
  });

  test('milestoneReached is ignored when already seen', () async {
    when(() => storyLoreService.isBeatSeen(StoryBeatId.darkMatterUnlocked)).thenReturn(true);
    final bloc = buildBloc()..add(const StoryLoreEvent.milestoneReached(StoryBeatId.darkMatterUnlocked));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.pendingBeat, isNull);
  });

  test('beatDismissed marks beat seen and clears pending', () async {
    final bloc = buildBloc()..add(const StoryLoreEvent.milestoneReached(StoryBeatId.firstBloodDrop));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const StoryLoreEvent.beatDismissed());
    await Future<void>.delayed(Duration.zero);

    verify(() => storyLoreService.markSeen(StoryBeatId.firstBloodDrop)).called(1);
    expect(bloc.state.pendingBeat, isNull);
    expect(bloc.state.seenBeats[StoryBeatId.firstBloodDrop], isTrue);
  });

  test('debugShow resets beat and queues dialog', () async {
    when(() => storyLoreService.isBeatSeen(StoryBeatId.abyssalHeartCrafted)).thenReturn(true);
    final bloc = buildBloc()
      ..add(const StoryLoreEvent.debugShow(StoryBeatId.abyssalHeartCrafted));
    await Future<void>.delayed(Duration.zero);

    verify(() => storyLoreService.resetBeat(StoryBeatId.abyssalHeartCrafted)).called(1);
    expect(bloc.state.pendingBeat, StoryBeatId.abyssalHeartCrafted);
    expect(bloc.state.seenBeats[StoryBeatId.abyssalHeartCrafted], isFalse);
  });

  test('endingTriggered sets pendingEndingPlay when not seen', () {
    final bloc = buildBloc()..add(const StoryLoreEvent.endingTriggered());

    expectLater(
      bloc.stream,
      emits(
        isA<StoryLoreState>()
            .having((s) => s.pendingEndingPlay, 'pendingEndingPlay', true)
            .having((s) => s.isEndingPlaying, 'isEndingPlaying', true),
      ),
    );
  });

  test('endingSequenceCompleted marks ending seen', () async {
    final bloc = buildBloc()..add(const StoryLoreEvent.endingTriggered());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const StoryLoreEvent.endingSequenceCompleted());
    await Future<void>.delayed(Duration.zero);

    verify(() => storyLoreService.markEndingSeen()).called(1);
    expect(bloc.state.hasSeenEnding, isTrue);
    expect(bloc.state.pendingEndingPlay, isFalse);
    expect(bloc.state.isEndingPlaying, isFalse);
  });

  test('debugReplayEnding clears ending flag and delegates replay to service', () async {
    when(() => storyLoreService.isEndingSeen()).thenReturn(true);
    final bloc = buildBloc()..add(const StoryLoreEvent.debugReplayEnding());
    await Future<void>.delayed(Duration.zero);

    verify(() => storyLoreService.debugReplayEnding()).called(1);
    expect(bloc.state.hasSeenEnding, isFalse);
  });

  test('prologueNextPage advances page index', () async {
    final bloc = buildBloc()..add(const StoryLoreEvent.prologueNextPage());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.prologuePageIndex, 1);
    expect(bloc.state.isPrologueLastPage, isTrue);
  });

  test('prologueReset clears page index', () async {
    final bloc = buildBloc()
      ..add(const StoryLoreEvent.prologueNextPage())
      ..add(const StoryLoreEvent.prologueReset());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.prologuePageIndex, 0);
    expect(StoryConstants.prologuePageCount, 2);
  });

  test('initial state queues onboarding when not seen', () {
    final bloc = buildBloc();
    expect(bloc.state.hasSeenOnboarding, isFalse);
    expect(bloc.state.pendingOnboardingPlay, isTrue);
  });

  test('onboardingCompleted marks onboarding seen', () async {
    final bloc = buildBloc()..add(const StoryLoreEvent.onboardingCompleted());
    await Future<void>.delayed(Duration.zero);

    verify(() => storyLoreService.markTutorialSegmentSeen(TutorialSegmentId.onboarding)).called(1);
    expect(bloc.state.hasSeenOnboarding, isTrue);
    expect(bloc.state.pendingOnboardingPlay, isFalse);
  });

  test('replayOnboarding clears tutorial flags and requeues play', () async {
    when(() => storyLoreService.isTutorialSegmentSeen(TutorialSegmentId.onboarding)).thenReturn(true);
    final bloc = buildBloc();
    expect(bloc.state.pendingOnboardingPlay, isFalse);

    bloc.add(const StoryLoreEvent.replayOnboarding());
    await Future<void>.delayed(Duration.zero);

    verify(() => storyLoreService.resetAllTutorialSegments()).called(1);
    expect(bloc.state.hasSeenOnboarding, isFalse);
    expect(bloc.state.pendingOnboardingPlay, isTrue);
    expect(bloc.state.seenTutorialSegments.values.every((seen) => !seen), isTrue);
  });

  test('tutorialSegmentCompleted marks tab segment seen', () async {
    when(() => storyLoreService.isTutorialSegmentSeen(TutorialSegmentId.onboarding)).thenReturn(true);
    final bloc = buildBloc()
      ..add(const StoryLoreEvent.tutorialSegmentCompleted(TutorialSegmentId.production));
    await Future<void>.delayed(Duration.zero);

    verify(() => storyLoreService.markTutorialSegmentSeen(TutorialSegmentId.production)).called(1);
    expect(bloc.state.hasSeenTutorialSegment(TutorialSegmentId.production), isTrue);
  });
}
