import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:injectable/injectable.dart';

part 'feedback_toast_event.dart';
part 'feedback_toast_state.dart';
part 'feedback_toast_bloc.freezed.dart';

/// Top-of-screen success notices for feedback submit.
///
/// App-scoped: provide once at [AppWidget] via `BlocProvider(create: getIt)`.
/// `@injectable` factory (not singleton) so dispose does not poison getIt.
@injectable
class FeedbackToastBloc extends SafeBloc<FeedbackToastEvent, FeedbackToastState> {
  FeedbackToastBloc() : super(const FeedbackToastState()) {
    on<_Enqueue>(_onEnqueue);
    on<_PresentationFinished>(_onPresentationFinished);
    on<_Reset>(_onReset);
  }

  void _onEnqueue(_Enqueue event, Emitter<FeedbackToastState> emit) {
    if (state.currentMessage == null) {
      emit(
        state.copyWith(
          currentMessage: event.message,
          presentationEpoch: state.presentationEpoch + 1,
        ),
      );
      return;
    }
    emit(state.copyWith(pending: [...state.pending, event.message]));
  }

  void _onPresentationFinished(_PresentationFinished event, Emitter<FeedbackToastState> emit) {
    if (state.pending.isEmpty) {
      emit(FeedbackToastState(presentationEpoch: state.presentationEpoch));
      return;
    }
    final next = state.pending.first;
    emit(
      state.copyWith(
        currentMessage: next,
        pending: state.pending.sublist(1),
        presentationEpoch: state.presentationEpoch + 1,
      ),
    );
  }

  void _onReset(_Reset event, Emitter<FeedbackToastState> emit) {
    emit(FeedbackToastState(presentationEpoch: state.presentationEpoch));
  }
}
