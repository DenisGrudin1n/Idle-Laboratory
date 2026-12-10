import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/features/home/domain/models/achievement_toast_event.dart';
import 'package:injectable/injectable.dart';

part 'achievement_toast_queue_event.dart';
part 'achievement_toast_queue_state.dart';
part 'achievement_toast_queue_bloc.freezed.dart';

/// Queues Steam-style toasts for [AchievementToastHost] (one visible at a time).
///
/// App-scoped: provide **once** at [AppWidget] via `BlocProvider(create: getIt)`.
/// Keep as `@injectable` factory (not `@lazySingleton`) so `BlocProvider` dispose
/// does not leave a closed instance in getIt.
@injectable
class AchievementToastQueueBloc
    extends SafeBloc<AchievementToastQueueEvent, AchievementToastQueueState> {
  AchievementToastQueueBloc() : super(const AchievementToastQueueState()) {
    on<_Enqueue>(_onEnqueue);
    on<_PresentationFinished>(_onPresentationFinished);
    on<_Reset>(_onReset);
  }

  void _onEnqueue(_Enqueue event, Emitter<AchievementToastQueueState> emit) {
    if (state.current == null) {
      emit(
        state.copyWith(
          current: event.toast,
          presentationEpoch: state.presentationEpoch + 1,
        ),
      );
      return;
    }
    emit(state.copyWith(pending: [...state.pending, event.toast]));
  }

  void _onPresentationFinished(_PresentationFinished event, Emitter<AchievementToastQueueState> emit) {
    if (state.pending.isEmpty) {
      emit(AchievementToastQueueState(presentationEpoch: state.presentationEpoch));
      return;
    }
    final next = state.pending.first;
    emit(
      state.copyWith(
        current: next,
        pending: state.pending.sublist(1),
        presentationEpoch: state.presentationEpoch + 1,
      ),
    );
  }

  void _onReset(_Reset event, Emitter<AchievementToastQueueState> emit) {
    emit(AchievementToastQueueState(presentationEpoch: state.presentationEpoch));
  }
}
