import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/core/enums/story_music_track.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/story_lore/story_lore_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/controllers/tutorial_controller.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/story/ending_apocalypse_overlay.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/story/ending_reveal_dialog.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/story/prologue_dialog.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/story/story_lore_dialog.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/story/to_be_continued_screen.dart';

/// Presentation coordinator for story cutscenes (dialogs + music intents via BLoC).
///
/// Mirrors [TutorialController]: UI orchestration stays here; game intents go through blocs.
class StoryLoreController {
  StoryLoreController._();

  /// Opening sequence: kind-magician prologue, then coach-mark tutorial.
  static Future<void> playPrologueThenTutorial(BuildContext context) async {
    if (!context.mounted) return;
    final lore = context.read<StoryLoreBloc>()
      ..add(const StoryLoreEvent.storyMusicStarted(StoryMusicTrack.intro));
    try {
      lore.add(const StoryLoreEvent.prologueReset());
      await PrologueDialog.show(context);
      if (!context.mounted) return;

      await _awaitTutorial(context);
      if (!context.mounted) return;

      lore.add(const StoryLoreEvent.onboardingCompleted());
      context.read<AchievementsBloc>().add(const AchievementsEvent.tutorialCompleted());
    } finally {
      lore.add(const StoryLoreEvent.storyMusicStopped());
    }
  }

  /// Shows a single mid-game lore beat modal.
  static Future<void> playBeat(BuildContext context, StoryBeatId beat) async {
    if (!context.mounted) return;
    final lore = context.read<StoryLoreBloc>()
      ..add(const StoryLoreEvent.storyMusicStarted(StoryMusicTrack.midgame));
    try {
      await StoryLoreDialog.show(context, beat: beat);
    } finally {
      lore.add(const StoryLoreEvent.storyMusicStopped());
    }
  }

  /// Full ending cutscene: apocalypse → evil reveal → epilogue screen.
  static Future<void> playEndingSequence(BuildContext context) async {
    if (!context.mounted) return;
    final lore = context.read<StoryLoreBloc>()
      ..add(const StoryLoreEvent.storyMusicStarted(StoryMusicTrack.endgame));
    try {
      await EndingApocalypseOverlay.play(context);
      if (!context.mounted) return;

      await EndingRevealDialog.show(context);
      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true).pop();
      if (!context.mounted) return;

      await ToBeContinuedScreen.show(context);
    } finally {
      lore.add(const StoryLoreEvent.storyMusicStopped());
    }
  }

  static Future<void> _awaitTutorial(BuildContext context) {
    final tutorialDone = Completer<void>();
    TutorialController.showTutorial(
      context,
      onFinish: () {
        if (!tutorialDone.isCompleted) {
          tutorialDone.complete();
        }
      },
    );
    return tutorialDone.future;
  }
}
