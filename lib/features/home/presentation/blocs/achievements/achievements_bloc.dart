import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/constants/achievements_catalog.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/features/home/domain/models/achievement_toast_event.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:idle_laboratory/features/home/domain/services/achievements_service.dart';
import 'package:injectable/injectable.dart';

part 'achievements_event.dart';
part 'achievements_bloc.freezed.dart';

/// Per-row UI model for the Achievements tab.
class AchievementListItem {
  const AchievementListItem({
    required this.definition,
    required this.tierProgress,
    this.unlockedAt,
  });

  final AchievementDefinition definition;
  final DateTime? unlockedAt;

  /// Completed tiers toward [AchievementDefinition.tierCount] (0 = locked start).
  final int tierProgress;

  bool get isUnlocked => unlockedAt != null;

  int get clampedTierProgress {
    final max = definition.tierCount;
    if (tierProgress < 0) return 0;
    if (tierProgress > max) return max;
    return tierProgress;
  }
}

class AchievementsState {
  const AchievementsState({
    required this.items,
    this.latestToast,
    this.toastNonce = 0,
  });

  factory AchievementsState.fromProgress(
    AchievementsProgressModel progress, {
    AchievementToastEvent? latestToast,
    int toastNonce = 0,
  }) {
    final items = AchievementsCatalog.all
        .map((definition) {
          final entry = progress.entries[definition.id.name];
          final unlockedMs = entry?.unlockedAtEpochMs;
          return AchievementListItem(
            definition: definition,
            unlockedAt: unlockedMs == null ? null : DateTime.fromMillisecondsSinceEpoch(unlockedMs),
            tierProgress: entry?.tierProgress ?? 0,
          );
        })
        .toList(growable: false);
    return AchievementsState(items: items, latestToast: latestToast, toastNonce: toastNonce);
  }

  final List<AchievementListItem> items;

  /// Latest toast payload for [AchievementToastHost] (via [toastNonce] changes).
  final AchievementToastEvent? latestToast;

  /// Bumps whenever a new toast should play (including repeats of the same id).
  final int toastNonce;

  int get unlockedCount => items.where((item) => item.isUnlocked).length;
  int get totalCount => items.length;

  AchievementsState copyWith({
    List<AchievementListItem>? items,
    AchievementToastEvent? latestToast,
    int? toastNonce,
  }) =>
      AchievementsState(
        items: items ?? this.items,
        latestToast: latestToast ?? this.latestToast,
        toastNonce: toastNonce ?? this.toastNonce,
      );
}

@injectable
class AchievementsBloc extends SafeBloc<AchievementsEvent, AchievementsState> {
  AchievementsBloc(this._achievementsService)
      : super(AchievementsState.fromProgress(AchievementsProgressModel.initial())) {
    on<_Started>(_onStarted);
    on<_SetWatching>(_onSetWatching);
    on<_ProgressUpdated>(_onProgressUpdated);
    on<_ToastReceived>(_onToastReceived);
    on<_MainTabVisited>((event, _) => _achievementsService.notifyMainTabVisited(event.tab));
    on<_StatisticsScrolledToEnd>((_, _) => _achievementsService.notifyStatisticsScrolledToEnd());
    on<_TutorialCompleted>((_, _) => _achievementsService.notifyTutorialCompleted());
    on<_TutorialReplayed>((_, _) => _achievementsService.notifyTutorialReplayed());
    on<_ScientificNotationEnabled>((_, _) => _achievementsService.notifyScientificNotationEnabled());
    on<_BloodstoneDetailOpened>((_, _) => _achievementsService.notifyBloodstoneDetailOpened());
    on<_EndingSequenceCompleted>((_, _) => _achievementsService.notifyEndingSequenceCompleted());
    on<_DebugTriggerTestAchievement>((_, _) {
      if (!kDebugMode) return;
      _achievementsService.debugTriggerTestAchievement();
    });

    // Global toast overlay only — list progress is gated via [AchievementsEvent.setWatching].
    _toastSubscription = _achievementsService.toast$.listen(
      (toast) => add(AchievementsEvent.toastReceived(toast)),
    );
    add(const AchievementsEvent.started());
  }

  final AchievementsService _achievementsService;
  StreamSubscription<AchievementsProgressModel>? _progressSubscription;
  StreamSubscription<AchievementToastEvent>? _toastSubscription;
  var _watching = false;

  Future<void> _onStarted(_Started event, Emitter<AchievementsState> emit) async {
    await _achievementsService.ready;
    if (!_watching) return;
    emit(
      AchievementsState.fromProgress(
        _achievementsService.current,
        latestToast: state.latestToast,
        toastNonce: state.toastNonce,
      ),
    );
  }

  Future<void> _onSetWatching(_SetWatching event, Emitter<AchievementsState> emit) async {
    if (event.watching) {
      if (_watching) return;
      _watching = true;
      await _achievementsService.ready;
      emit(
        AchievementsState.fromProgress(
          _achievementsService.current,
          latestToast: state.latestToast,
          toastNonce: state.toastNonce,
        ),
      );
      _progressSubscription ??= _achievementsService.progress$.listen(
        (progress) => add(AchievementsEvent.progressUpdated(progress)),
      );
      return;
    }

    if (!_watching) return;
    _watching = false;
    final sub = _progressSubscription;
    _progressSubscription = null;
    await sub?.cancel();
  }

  void _onProgressUpdated(_ProgressUpdated event, Emitter<AchievementsState> emit) {
    if (!_watching) return;
    emit(
      AchievementsState.fromProgress(
        event.progress,
        latestToast: state.latestToast,
        toastNonce: state.toastNonce,
      ),
    );
  }

  void _onToastReceived(_ToastReceived event, Emitter<AchievementsState> emit) {
    emit(state.copyWith(latestToast: event.toast, toastNonce: state.toastNonce + 1));
  }

  @override
  Future<void> close() async {
    await _progressSubscription?.cancel();
    await _toastSubscription?.cancel();
    return super.close();
  }
}
