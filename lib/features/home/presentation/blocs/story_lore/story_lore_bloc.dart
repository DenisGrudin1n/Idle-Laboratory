import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/constants/story_constants.dart';
import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/core/enums/story_music_track.dart';
import 'package:idle_laboratory/core/enums/tutorial_segment_id.dart';
import 'package:idle_laboratory/features/home/domain/services/audio_service.dart';
import 'package:idle_laboratory/features/home/domain/services/story_lore_service.dart';
import 'package:injectable/injectable.dart';

part 'story_lore_event.dart';
part 'story_lore_state.dart';
part 'story_lore_bloc.freezed.dart';

@injectable
class StoryLoreBloc extends SafeBloc<StoryLoreEvent, StoryLoreState> {
  StoryLoreBloc(this._storyLoreService, this._audioService) : super(StoryLoreState.initial(_storyLoreService)) {
    on<_MilestoneReached>((event, emit) => _tryQueueBeat(event.beat, emit));
    on<_BeatDismissed>(_onBeatDismissed);
    on<_DebugShow>(_onDebugShow);
    on<_EndingTriggered>(_onEndingTriggered);
    on<_EndingSequenceCompleted>(_onEndingSequenceCompleted);
    on<_DebugReplayEnding>(_onDebugReplayEnding);
    on<_ProloguePageChanged>(_onProloguePageChanged);
    on<_PrologueNextPage>(_onPrologueNextPage);
    on<_PrologueReset>((event, emit) => emit(state.copyWith(prologuePageIndex: 0)));
    on<_OnboardingCompleted>(_onOnboardingCompleted);
    on<_ReplayOnboarding>(_onReplayOnboarding);
    on<_TutorialSegmentCompleted>(_onTutorialSegmentCompleted);
    on<_StoryMusicStarted>(_onStoryMusicStarted);
    on<_StoryMusicStopped>(_onStoryMusicStopped);

    _subscriptions.addAll([
      _storyLoreService.milestoneBeats$.listen((beat) => add(StoryLoreEvent.milestoneReached(beat))),
      _storyLoreService.endingTrigger$.listen((_) => add(const StoryLoreEvent.endingTriggered())),
    ]);
  }

  final StoryLoreService _storyLoreService;
  final AudioService _audioService;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  void _tryQueueBeat(StoryBeatId beat, Emitter<StoryLoreState> emit) {
    if (state.pendingBeat != null) return;
    if (state.seenBeats[beat] ?? false) return;
    emit(state.copyWith(pendingBeat: beat));
  }

  Future<void> _onBeatDismissed(_BeatDismissed event, Emitter<StoryLoreState> emit) async {
    final beat = state.pendingBeat;
    if (beat == null) return;

    await _storyLoreService.markSeen(beat);
    emit(state.copyWith(pendingBeat: null, seenBeats: {...state.seenBeats, beat: true}));
  }

  Future<void> _onDebugShow(_DebugShow event, Emitter<StoryLoreState> emit) async {
    await _storyLoreService.resetBeat(event.beat);
    emit(state.copyWith(pendingBeat: event.beat, seenBeats: {...state.seenBeats, event.beat: false}));
  }

  void _onEndingTriggered(_EndingTriggered event, Emitter<StoryLoreState> emit) {
    if (state.hasSeenEnding || state.isEndingPlaying) return;
    emit(state.copyWith(pendingEndingPlay: true, isEndingPlaying: true));
  }

  Future<void> _onEndingSequenceCompleted(_EndingSequenceCompleted event, Emitter<StoryLoreState> emit) async {
    await _storyLoreService.markEndingSeen();
    emit(state.copyWith(hasSeenEnding: true, isEndingPlaying: false, pendingEndingPlay: false));
  }

  Future<void> _onDebugReplayEnding(_DebugReplayEnding event, Emitter<StoryLoreState> emit) async {
    if (state.isEndingPlaying) return;
    emit(state.copyWith(hasSeenEnding: false, pendingEndingPlay: false, isEndingPlaying: false));
    await _storyLoreService.debugReplayEnding();
  }

  void _onProloguePageChanged(_ProloguePageChanged event, Emitter<StoryLoreState> emit) {
    final pageIndex = event.pageIndex;
    if (pageIndex < 0 || pageIndex >= StoryConstants.prologuePageCount) return;
    if (pageIndex == state.prologuePageIndex) return;
    emit(state.copyWith(prologuePageIndex: pageIndex));
  }

  void _onPrologueNextPage(_PrologueNextPage event, Emitter<StoryLoreState> emit) {
    if (state.isPrologueLastPage) return;
    emit(state.copyWith(prologuePageIndex: state.prologuePageIndex + 1));
  }

  Future<void> _onOnboardingCompleted(_OnboardingCompleted event, Emitter<StoryLoreState> emit) async {
    await _storyLoreService.markTutorialSegmentSeen(TutorialSegmentId.onboarding);
    emit(
      state.copyWith(
        hasSeenOnboarding: true,
        pendingOnboardingPlay: false,
        seenTutorialSegments: {
          ...state.seenTutorialSegments,
          TutorialSegmentId.onboarding: true,
        },
      ),
    );
  }

  Future<void> _onReplayOnboarding(_ReplayOnboarding event, Emitter<StoryLoreState> emit) async {
    if (state.pendingOnboardingPlay) return;
    await _storyLoreService.resetAllTutorialSegments();
    emit(
      state.copyWith(
        hasSeenOnboarding: false,
        pendingOnboardingPlay: true,
        seenTutorialSegments: {for (final segment in TutorialSegmentId.values) segment: false},
        prologuePageIndex: 0,
      ),
    );
  }

  Future<void> _onTutorialSegmentCompleted(
    _TutorialSegmentCompleted event,
    Emitter<StoryLoreState> emit,
  ) async {
    final segment = event.segment;
    if (segment == TutorialSegmentId.onboarding) return;
    if (state.hasSeenTutorialSegment(segment)) return;
    await _storyLoreService.markTutorialSegmentSeen(segment);
    emit(
      state.copyWith(
        seenTutorialSegments: {...state.seenTutorialSegments, segment: true},
      ),
    );
  }

  Future<void> _onStoryMusicStarted(_StoryMusicStarted event, Emitter<StoryLoreState> emit) async {
    await _audioService.playStoryMusic(event.track);
  }

  Future<void> _onStoryMusicStopped(_StoryMusicStopped event, Emitter<StoryLoreState> emit) async {
    await _audioService.stopStoryMusic();
  }

  @override
  Future<void> close() async {
    await Future.wait(_subscriptions.map((subscription) => subscription.cancel()));
    _subscriptions.clear();
    return super.close();
  }
}
