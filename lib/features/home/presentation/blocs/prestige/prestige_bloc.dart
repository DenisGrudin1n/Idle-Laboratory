import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/features/home/domain/models/prestige_state_model/prestige_state_model.dart';
import 'package:idle_laboratory/features/home/domain/services/prestige_service.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

part 'prestige_event.dart';
part 'prestige_state.dart';
part 'prestige_bloc.freezed.dart';

@injectable
class PrestigeBloc extends SafeBloc<PrestigeEvent, PrestigeState> {
  PrestigeBloc(this._prestigeService) : super(PrestigeState(prestigeState: PrestigeStateModel.initial())) {
    on<_PrestigeStateChanged>(_onPrestigeStateChanged);
    on<_Start>(_onStart);
    on<_Prestige>(_onPrestige);
    on<_ResetPrestige>(_onResetPrestige);
    on<_SetWatching>(_onSetWatching);
  }

  final PrestigeService _prestigeService;
  StreamSubscription<PrestigeStateModel>? _prestigeSubscription;
  bool _watching = false;

  static const _hotUiThrottle = GameBalance.streamDistinctThrottle;

  Future<void> _onSetWatching(_SetWatching event, Emitter<PrestigeState> emit) async {
    if (event.watching) {
      if (_watching) return;
      _watching = true;
      emit(state.copyWith(prestigeState: _prestigeService.currentState));
      _prestigeSubscription = _prestigeService.prestigeState$
          .throttleTime(_hotUiThrottle, trailing: true)
          .listen((prestigeState) => add(PrestigeEvent.prestigeStateChanged(prestigeState)));
      return;
    }
    if (!_watching) return;
    _watching = false;
    final subscription = _prestigeSubscription;
    _prestigeSubscription = null;
    await subscription?.cancel();
  }

  void _onPrestigeStateChanged(_PrestigeStateChanged event, Emitter<PrestigeState> emit) {
    if (!_watching) return;
    emit(state.copyWith(prestigeState: event.prestigeState));
  }

  void _onStart(_Start event, Emitter<PrestigeState> emit) => _prestigeService.start();

  Future<void> _onPrestige(_Prestige event, Emitter<PrestigeState> emit) => _prestigeService.performPrestige();

  Future<void> _onResetPrestige(_ResetPrestige event, Emitter<PrestigeState> emit) => _prestigeService.reset();

  @override
  Future<void> close() async {
    await _prestigeSubscription?.cancel();
    return super.close();
  }
}
